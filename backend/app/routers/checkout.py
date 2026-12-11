"""
BP Tech Inventory Management System
Stripe Embedded Checkout Router
"""

from typing import List
import json
import stripe
from fastapi import APIRouter, Depends, HTTPException
from pydantic import BaseModel, Field
from sqlalchemy.orm import Session

from app.config import STRIPE_SECRET_KEY, STRIPE_PUBLISHABLE_KEY, DOMAIN
from app.database import get_db
from app.models.product import Product
from app.models.inventory import Inventory
from app.models.stock_movement import StockMovement

stripe.api_key = STRIPE_SECRET_KEY
stripe.api_version = "2026-03-25.dahlia"

router = APIRouter(prefix="/api", tags=["Checkout"])


class CheckoutItem(BaseModel):
    product_id: int
    quantity: int = Field(gt=0)


class CreateCheckoutSessionRequest(BaseModel):
    items: List[CheckoutItem] = Field(min_length=1)


@router.post("/create-checkout-session")
def create_checkout_session(payload: CreateCheckoutSessionRequest, db: Session = Depends(get_db)):
    """Create a Stripe Checkout Session for the embedded payment form using live catalogue prices."""
    if not STRIPE_SECRET_KEY or STRIPE_SECRET_KEY.endswith("..."):
        raise HTTPException(
            status_code=500,
            detail="STRIPE_SECRET_KEY is not configured in backend/.env.",
        )

    line_items = []
    for item in payload.items:
        product = (
            db.query(Product)
            .filter(Product.product_id == item.product_id, Product.product_status == "Active")
            .first()
        )
        if not product:
            raise HTTPException(status_code=404, detail=f"Product ID {item.product_id} not found or inactive.")

        inv = db.query(Inventory).filter(Inventory.product_id == item.product_id).first()
        available = inv.quantity_available if inv else 0
        if available < item.quantity:
            raise HTTPException(
                status_code=400,
                detail=f"Insufficient stock for {product.product_name} (available: {available}).",
            )

        unit_amount_sen = int(round(float(product.selling_price) * 100))
        if unit_amount_sen < 200:  # Stripe MYR minimum is RM 2.00 (200 sen)
            raise HTTPException(
                status_code=400,
                detail=f"{product.product_name} price (RM {product.selling_price}) is below Stripe MYR minimum (RM 2.00).",
            )

        line_items.append(
            {
                "price_data": {
                    "currency": "myr",
                    "product_data": {
                        "name": product.product_name,
                        "description": f"SKU: {product.sku} | Condition: {product.condition}",
                    },
                    "unit_amount": unit_amount_sen,
                },
                "quantity": item.quantity,
            }
        )

    mode = "payment"

    session_params = {
        "ui_mode": "form",
        "mode": mode,
        "billing_address_collection": "required",
        "phone_number_collection": {"enabled": False},
        "automatic_tax": {"enabled": False},
        "submit_type": "auto",
        "shipping_address_collection": {"allowed_countries": ["MY"]},
        "name_collection": {"individual": {"enabled": True}},
        "integration_identifier": "custom_embedded_web_0001",
        "return_url": f"{DOMAIN}/return.html?session_id={{CHECKOUT_SESSION_ID}}",
        "line_items": line_items,
        "metadata": {
            "items": json.dumps(
                [{"product_id": i.product_id, "quantity": i.quantity} for i in payload.items]
            )
        },
    }

    if mode == "subscription":
        session_params["payment_method_collection"] = "always"

    try:
        session = stripe.checkout.Session.create(**session_params)
        return {
            "client_secret": session.client_secret,
            "publishable_key": STRIPE_PUBLISHABLE_KEY,
        }
    except Exception as e:
        raise HTTPException(status_code=400, detail=str(e))


@router.get("/checkout-session/{session_id}")
def get_checkout_session_status(session_id: str, db: Session = Depends(get_db)):
    """Retrieve Checkout Session status and deduct stock once payment is confirmed."""
    try:
        session = stripe.checkout.Session.retrieve(session_id)
        if session.payment_status == "paid" or session.status == "complete":
            already_logged = (
                db.query(StockMovement)
                .filter(StockMovement.remarks.contains(session_id))
                .first()
            )
            metadata_dict = session.metadata.to_dict() if session.metadata else {}
            if not already_logged and metadata_dict.get("items"):
                purchased_items = json.loads(metadata_dict["items"])
                for item in purchased_items:
                    inv = (
                        db.query(Inventory)
                        .filter(Inventory.product_id == item["product_id"])
                        .first()
                    )
                    if inv:
                        inv.quantity_available = max(0, inv.quantity_available - item["quantity"])
                    db.add(
                        StockMovement(
                            product_id=item["product_id"],
                            movement_type="OUT",
                            quantity=item["quantity"],
                            remarks=f"Stripe Checkout {session_id}",
                        )
                    )
                db.commit()

        return {
            "status": session.status,
            "payment_status": session.payment_status,
            "customer_email": session.customer_details.email if session.customer_details else None,
        }
    except Exception as e:
        db.rollback()
        raise HTTPException(status_code=400, detail=str(e))
