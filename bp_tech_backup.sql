--
-- PostgreSQL database dump
--

\restrict hTUdteGPfy7PFCzPPe7WVQM8woGm5QloSo4VYRT4N0qW5bqk27ujCKqekuJ9RQp

-- Dumped from database version 18.6
-- Dumped by pg_dump version 18.6

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

ALTER TABLE IF EXISTS ONLY public.stock_movements DROP CONSTRAINT IF EXISTS stock_movements_product_id_fkey;
ALTER TABLE IF EXISTS ONLY public.products DROP CONSTRAINT IF EXISTS products_supplier_id_fkey;
ALTER TABLE IF EXISTS ONLY public.products DROP CONSTRAINT IF EXISTS products_category_id_fkey;
ALTER TABLE IF EXISTS ONLY public.inventory DROP CONSTRAINT IF EXISTS inventory_product_id_fkey;
DROP INDEX IF EXISTS public.ix_suppliers_supplier_name;
DROP INDEX IF EXISTS public.ix_suppliers_supplier_id;
DROP INDEX IF EXISTS public.ix_stock_movements_movement_id;
DROP INDEX IF EXISTS public.ix_products_sku;
DROP INDEX IF EXISTS public.ix_products_product_name;
DROP INDEX IF EXISTS public.ix_products_product_id;
DROP INDEX IF EXISTS public.ix_inventory_inventory_id;
DROP INDEX IF EXISTS public.ix_categories_category_name;
DROP INDEX IF EXISTS public.ix_categories_category_id;
DROP INDEX IF EXISTS public.ix_admins_username;
DROP INDEX IF EXISTS public.ix_admins_admin_id;
ALTER TABLE IF EXISTS ONLY public.suppliers DROP CONSTRAINT IF EXISTS suppliers_pkey;
ALTER TABLE IF EXISTS ONLY public.stock_movements DROP CONSTRAINT IF EXISTS stock_movements_pkey;
ALTER TABLE IF EXISTS ONLY public.products DROP CONSTRAINT IF EXISTS products_pkey;
ALTER TABLE IF EXISTS ONLY public.inventory DROP CONSTRAINT IF EXISTS inventory_product_id_key;
ALTER TABLE IF EXISTS ONLY public.inventory DROP CONSTRAINT IF EXISTS inventory_pkey;
ALTER TABLE IF EXISTS ONLY public.categories DROP CONSTRAINT IF EXISTS categories_pkey;
ALTER TABLE IF EXISTS ONLY public.admins DROP CONSTRAINT IF EXISTS admins_pkey;
ALTER TABLE IF EXISTS ONLY public.admins DROP CONSTRAINT IF EXISTS admins_email_key;
ALTER TABLE IF EXISTS public.suppliers ALTER COLUMN supplier_id DROP DEFAULT;
ALTER TABLE IF EXISTS public.stock_movements ALTER COLUMN movement_id DROP DEFAULT;
ALTER TABLE IF EXISTS public.products ALTER COLUMN product_id DROP DEFAULT;
ALTER TABLE IF EXISTS public.inventory ALTER COLUMN inventory_id DROP DEFAULT;
ALTER TABLE IF EXISTS public.categories ALTER COLUMN category_id DROP DEFAULT;
ALTER TABLE IF EXISTS public.admins ALTER COLUMN admin_id DROP DEFAULT;
DROP SEQUENCE IF EXISTS public.suppliers_supplier_id_seq;
DROP TABLE IF EXISTS public.suppliers;
DROP SEQUENCE IF EXISTS public.stock_movements_movement_id_seq;
DROP TABLE IF EXISTS public.stock_movements;
DROP SEQUENCE IF EXISTS public.products_product_id_seq;
DROP TABLE IF EXISTS public.products;
DROP SEQUENCE IF EXISTS public.inventory_inventory_id_seq;
DROP TABLE IF EXISTS public.inventory;
DROP SEQUENCE IF EXISTS public.categories_category_id_seq;
DROP TABLE IF EXISTS public.categories;
DROP SEQUENCE IF EXISTS public.admins_admin_id_seq;
DROP TABLE IF EXISTS public.admins;
SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: admins; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.admins (
    admin_id integer NOT NULL,
    username character varying(50) NOT NULL,
    hashed_password character varying(255) NOT NULL,
    email character varying(150) NOT NULL,
    created_at timestamp without time zone NOT NULL
);


--
-- Name: admins_admin_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.admins_admin_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: admins_admin_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.admins_admin_id_seq OWNED BY public.admins.admin_id;


--
-- Name: categories; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.categories (
    category_id integer NOT NULL,
    category_name character varying(100) NOT NULL,
    description text
);


--
-- Name: categories_category_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.categories_category_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: categories_category_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.categories_category_id_seq OWNED BY public.categories.category_id;


--
-- Name: inventory; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.inventory (
    inventory_id integer NOT NULL,
    product_id integer NOT NULL,
    quantity_available integer NOT NULL,
    reorder_level integer NOT NULL,
    last_updated timestamp without time zone NOT NULL,
    CONSTRAINT check_positive_quantity CHECK ((quantity_available >= 0)),
    CONSTRAINT check_positive_reorder_level CHECK ((reorder_level >= 0))
);


--
-- Name: inventory_inventory_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.inventory_inventory_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: inventory_inventory_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.inventory_inventory_id_seq OWNED BY public.inventory.inventory_id;


--
-- Name: products; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.products (
    product_id integer NOT NULL,
    category_id integer NOT NULL,
    supplier_id integer,
    product_name character varying(150) NOT NULL,
    sku character varying(50) NOT NULL,
    description text,
    condition character varying(20) NOT NULL,
    selling_price numeric(10,2) NOT NULL,
    image_url text,
    product_status character varying(20) NOT NULL,
    CONSTRAINT check_positive_price CHECK ((selling_price >= (0)::numeric)),
    CONSTRAINT check_valid_condition CHECK (((condition)::text = ANY ((ARRAY['New'::character varying, 'Used'::character varying])::text[]))),
    CONSTRAINT check_valid_status CHECK (((product_status)::text = ANY ((ARRAY['Active'::character varying, 'Discontinued'::character varying])::text[])))
);


--
-- Name: products_product_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.products_product_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: products_product_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.products_product_id_seq OWNED BY public.products.product_id;


--
-- Name: stock_movements; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.stock_movements (
    movement_id integer NOT NULL,
    product_id integer NOT NULL,
    movement_type character varying(20) NOT NULL,
    quantity integer NOT NULL,
    movement_date timestamp without time zone NOT NULL,
    remarks text,
    CONSTRAINT check_positive_movement_quantity CHECK ((quantity > 0)),
    CONSTRAINT check_valid_movement_type CHECK (((movement_type)::text = ANY ((ARRAY['IN'::character varying, 'OUT'::character varying, 'ADJUSTMENT'::character varying])::text[])))
);


--
-- Name: stock_movements_movement_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.stock_movements_movement_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: stock_movements_movement_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.stock_movements_movement_id_seq OWNED BY public.stock_movements.movement_id;


--
-- Name: suppliers; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.suppliers (
    supplier_id integer NOT NULL,
    supplier_name character varying(150) NOT NULL,
    contact_number character varying(20),
    email character varying(150),
    address text
);


--
-- Name: suppliers_supplier_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.suppliers_supplier_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: suppliers_supplier_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.suppliers_supplier_id_seq OWNED BY public.suppliers.supplier_id;


--
-- Name: admins admin_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.admins ALTER COLUMN admin_id SET DEFAULT nextval('public.admins_admin_id_seq'::regclass);


--
-- Name: categories category_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.categories ALTER COLUMN category_id SET DEFAULT nextval('public.categories_category_id_seq'::regclass);


--
-- Name: inventory inventory_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.inventory ALTER COLUMN inventory_id SET DEFAULT nextval('public.inventory_inventory_id_seq'::regclass);


--
-- Name: products product_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products ALTER COLUMN product_id SET DEFAULT nextval('public.products_product_id_seq'::regclass);


--
-- Name: stock_movements movement_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.stock_movements ALTER COLUMN movement_id SET DEFAULT nextval('public.stock_movements_movement_id_seq'::regclass);


--
-- Name: suppliers supplier_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.suppliers ALTER COLUMN supplier_id SET DEFAULT nextval('public.suppliers_supplier_id_seq'::regclass);


--
-- Data for Name: admins; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.admins (admin_id, username, hashed_password, email, created_at) FROM stdin;
1	admin	$2b$12$Vz9loN34lstoPIJKBgqV6.9SO15Q18S37/qb57EjFk2DerfYmSbQ6	admin@bptech.com	2026-11-12 01:04:01.373677
\.


--
-- Data for Name: categories; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.categories (category_id, category_name, description) FROM stdin;
1	Processors	CPUs from AMD Ryzen and Intel Core series
2	Graphics Cards	NVIDIA GeForce and AMD Radeon GPUs for gaming & workstation
3	Motherboards	AM4, AM5, LGA1700, and LGA1851 motherboards
4	RAM	DDR4 and DDR5 desktop gaming memory modules
5	Storage	Fast NVMe M.2 SSDs and high-capacity SATA HDDs
6	Power Supplies	80 PLUS Bronze, Gold, and Platinum power supply units
7	PC Accessories	Gaming peripherals, fans, cables, and PC building accessories
8	GPU	Graphics cards — new and used, NVIDIA GeForce series. Trade-in accepted.
9	CPU	Processors — AMD Ryzen (AM4/AM5) and Intel. Trade-in accepted.
10	Motherboard	Motherboards — AM4, AM5, Intel DDR4 and DDR5 platforms. Trade-in accepted.
11	SSD	Solid State Drives — SATA 2.5" and NVMe M.2.
12	HDD	Hard Disk Drives — 2.5" and 3.5" storage.
13	PSU	Power Supply Units — 80 PLUS certified, various wattages.
14	Case	PC cases — Micro-ATX and Mid-Tower with fan bundles.
15	CPU Cooler	Air coolers and AIO liquid coolers for CPU.
16	Monitor	PC monitors — FHD IPS panels with high refresh rates.
17	Fan	Case fans and laptop cooling fans — ARGB and USB magic fans.
18	Keyboard	Gaming and mechanical keyboards.
19	Mouse	Wired and wireless gaming mice.
20	Headset	Gaming headsets — wired and wireless.
21	Speaker	PC speakers.
22	Controller	Gaming controllers — wired and wireless.
23	Accessories	Miscellaneous PC accessories, cables, adapters, and thermal compounds.
\.


--
-- Data for Name: inventory; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.inventory (inventory_id, product_id, quantity_available, reorder_level, last_updated) FROM stdin;
1	1	14	5	2026-11-12 01:04:01.443615
2	2	8	4	2026-11-12 01:04:01.462613
3	3	3	2	2026-11-12 01:04:01.469681
4	4	6	3	2026-11-12 01:04:01.476084
5	5	10	4	2026-11-12 01:04:01.482938
6	6	25	8	2026-11-12 01:04:01.489252
7	7	2	3	2026-11-12 01:04:01.495872
8	8	18	5	2026-11-12 01:04:01.502467
9	9	12	4	2026-11-12 01:04:01.508083
10	10	30	10	2026-11-12 01:04:01.513612
11	11	1	2	2026-11-12 01:04:01.516367
12	12	2	1	2026-11-12 01:16:14.120621
13	13	2	1	2026-11-12 01:16:14.134005
14	14	2	1	2026-11-12 01:16:14.141452
15	15	2	1	2026-11-12 01:16:14.147908
16	16	1	1	2026-11-12 01:16:14.155615
17	17	1	1	2026-11-12 01:16:14.162203
18	18	1	1	2026-11-12 01:16:14.168829
19	19	1	1	2026-11-12 01:16:14.174294
20	20	1	1	2026-11-12 01:16:14.179618
21	21	1	1	2026-11-12 01:16:14.185483
22	22	5	2	2026-11-12 01:16:14.190957
23	23	4	2	2026-11-12 01:16:14.196071
24	24	4	2	2026-11-12 01:16:14.20154
25	25	3	2	2026-11-12 01:16:14.206562
26	26	3	2	2026-11-12 01:16:14.211585
27	27	10	4	2026-11-12 01:16:14.218671
28	28	8	3	2026-11-12 01:16:14.223515
29	29	6	3	2026-11-12 01:16:14.228432
30	30	4	2	2026-11-12 01:16:14.233466
31	31	8	3	2026-11-12 01:16:14.238237
32	32	6	3	2026-11-12 01:16:14.243082
33	33	5	2	2026-11-12 01:16:14.248313
34	34	4	2	2026-11-12 01:16:14.253306
35	35	3	2	2026-11-12 01:16:14.258206
36	36	6	3	2026-11-12 01:16:14.264929
37	37	8	3	2026-11-12 01:16:14.269984
38	38	6	3	2026-11-12 01:16:14.274896
39	39	2	1	2026-11-12 01:16:14.280775
40	40	8	3	2026-11-12 01:16:14.285872
41	41	8	3	2026-11-12 01:16:14.290715
42	42	6	3	2026-11-12 01:16:14.296128
43	43	6	2	2026-11-12 01:16:14.301211
44	44	3	1	2026-11-12 01:16:14.306188
45	45	8	3	2026-11-12 01:16:14.311471
46	46	5	2	2026-11-12 01:16:14.316425
47	47	5	2	2026-11-12 01:16:14.321393
48	48	6	2	2026-11-12 01:16:14.327127
49	49	5	2	2026-11-12 01:16:14.331979
50	50	4	2	2026-11-12 01:16:14.336994
51	51	5	2	2026-11-12 01:16:14.34203
52	52	4	2	2026-11-12 01:16:14.346817
53	53	5	2	2026-11-12 01:16:14.351861
54	54	4	2	2026-11-12 01:16:14.356966
55	55	3	1	2026-11-12 01:16:14.361757
56	56	4	2	2026-11-12 01:16:14.366571
57	57	3	1	2026-11-12 01:16:14.371296
58	58	3	1	2026-11-12 01:16:14.376461
59	59	3	1	2026-11-12 01:16:14.381459
60	60	3	1	2026-11-12 01:16:14.386352
61	61	6	2	2026-11-12 01:16:14.391858
62	62	3	1	2026-11-12 01:16:14.39673
63	63	3	1	2026-11-12 01:16:14.401585
64	64	3	1	2026-11-12 01:16:14.406663
65	65	4	2	2026-11-12 01:16:14.411393
66	66	3	1	2026-11-12 01:16:14.41617
67	67	15	5	2026-11-12 01:16:14.421348
68	68	12	5	2026-11-12 01:16:14.426149
69	69	10	4	2026-11-12 01:16:14.430912
70	70	10	4	2026-11-12 01:16:14.436823
71	71	8	3	2026-11-12 01:16:14.442555
72	72	12	5	2026-11-12 01:16:14.448045
73	73	10	4	2026-11-12 01:16:14.455495
74	74	10	4	2026-11-12 01:16:14.460915
75	75	8	3	2026-11-12 01:16:14.466038
76	76	10	5	2026-11-12 01:16:14.471072
77	77	12	5	2026-11-12 01:16:14.475933
78	78	10	4	2026-11-12 01:16:14.481489
79	79	12	5	2026-11-12 01:16:14.486618
80	80	8	3	2026-11-12 01:16:14.491742
81	81	6	2	2026-11-12 01:16:14.497213
82	82	8	3	2026-11-12 01:16:14.504055
83	83	8	3	2026-11-12 01:16:14.510039
84	84	6	3	2026-11-12 01:16:14.515765
85	85	3	1	2026-11-12 01:16:14.521103
86	86	5	2	2026-11-12 01:16:14.526665
87	87	4	2	2026-11-12 01:16:14.531975
88	88	3	1	2026-11-12 01:16:14.536874
89	89	8	3	2026-11-12 01:16:14.54214
90	90	6	2	2026-11-12 01:16:14.547288
91	91	4	2	2026-11-12 01:16:14.552426
92	92	6	2	2026-11-12 01:16:14.557453
93	93	8	3	2026-11-12 01:16:14.562435
94	94	8	3	2026-11-12 01:16:14.567221
95	95	8	3	2026-11-12 01:16:14.572497
96	96	6	2	2026-11-12 01:16:14.577738
97	97	8	3	2026-11-12 01:16:14.582771
98	98	10	4	2026-11-12 01:16:14.588136
99	99	10	4	2026-11-12 01:16:14.593061
100	100	4	2	2026-11-12 01:16:14.598075
101	101	8	3	2026-11-12 01:16:14.60304
102	102	6	2	2026-11-12 01:16:14.608128
103	103	4	2	2026-11-12 01:16:14.612917
104	104	8	3	2026-11-12 01:16:14.617825
105	105	8	3	2026-11-12 01:16:14.623375
106	106	6	2	2026-11-12 01:16:14.629031
107	107	4	2	2026-11-12 01:16:14.634658
108	108	4	2	2026-11-12 01:16:14.639724
109	109	3	1	2026-11-12 01:16:14.64458
110	110	8	3	2026-11-12 01:16:14.649661
111	111	8	3	2026-11-12 01:16:14.654575
112	112	6	2	2026-11-12 01:16:14.659484
113	113	6	2	2026-11-12 01:16:14.664482
114	114	5	2	2026-11-12 01:16:14.669919
115	115	5	2	2026-11-12 01:16:14.675718
116	116	5	2	2026-11-12 01:16:14.681678
117	117	4	2	2026-11-12 01:16:14.686765
118	118	4	2	2026-11-12 01:16:14.691581
119	119	4	2	2026-11-12 01:16:14.696345
120	120	4	2	2026-11-12 01:16:14.701282
121	121	8	3	2026-11-12 01:16:14.705962
122	122	5	2	2026-11-12 01:16:14.710777
123	123	4	2	2026-11-12 01:16:14.715851
124	124	10	4	2026-11-12 01:16:14.720623
125	125	8	3	2026-11-12 01:16:14.725459
126	126	6	2	2026-11-12 01:16:14.730769
127	127	4	2	2026-11-12 01:16:14.735515
128	128	12	5	2026-11-12 01:16:14.740341
129	129	10	4	2026-11-12 01:16:14.745283
130	130	8	3	2026-11-12 01:16:14.750078
131	131	6	2	2026-11-12 01:16:14.75484
132	132	6	2	2026-11-12 01:16:14.759816
133	133	5	2	2026-11-12 01:16:14.764578
134	134	5	2	2026-11-12 01:16:14.769299
135	135	4	2	2026-11-12 01:16:14.774339
136	136	3	1	2026-11-12 01:16:14.779205
137	137	4	2	2026-11-12 01:16:14.784214
138	138	3	1	2026-11-12 01:16:14.789466
139	139	4	2	2026-11-12 01:16:14.794536
140	140	5	2	2026-11-12 01:16:14.799256
141	141	6	2	2026-11-12 01:16:14.804214
142	142	8	3	2026-11-12 01:16:14.809129
143	143	15	5	2026-11-12 01:16:14.81432
144	144	15	5	2026-11-12 01:16:14.819099
145	145	12	5	2026-11-12 01:16:14.824157
146	146	10	4	2026-11-12 01:16:14.829132
147	147	10	4	2026-11-12 01:16:14.834024
148	148	10	4	2026-11-12 01:16:14.838953
149	149	50	15	2026-11-12 01:16:14.843704
150	150	30	10	2026-11-12 01:16:14.848454
151	151	10	4	2026-11-12 01:16:14.853687
152	152	8	3	2026-11-12 01:16:14.858421
153	153	10	4	2026-11-12 01:16:14.86334
154	154	6	2	2026-11-12 01:16:14.868412
155	155	5	2	2026-11-12 01:16:14.873277
156	156	5	2	2026-11-12 01:16:14.878089
157	157	5	2	2026-11-12 01:16:14.883556
158	158	5	2	2026-11-12 01:16:14.888977
159	159	4	2	2026-11-12 01:16:14.895551
160	160	4	2	2026-11-12 01:16:14.900886
161	161	4	2	2026-11-12 01:16:14.905824
162	162	15	5	2026-11-12 01:16:14.910771
163	163	12	5	2026-11-12 01:16:14.91703
164	164	10	4	2026-11-12 01:16:14.922097
165	165	10	4	2026-11-12 01:16:14.927071
166	166	8	3	2026-11-12 01:16:14.933165
167	167	6	2	2026-11-12 01:16:14.939231
168	168	8	3	2026-11-12 01:16:14.944923
169	169	6	2	2026-11-12 01:16:14.949812
170	170	6	2	2026-11-12 01:16:14.955248
171	171	10	4	2026-11-12 01:16:14.964342
172	172	10	4	2026-11-12 01:16:14.969548
173	173	6	2	2026-11-12 01:16:14.974597
174	174	6	2	2026-11-12 01:16:14.979895
175	175	5	2	2026-11-12 01:16:14.985008
176	176	10	4	2026-11-12 01:16:14.990151
177	177	10	4	2026-11-12 01:16:14.995386
178	178	8	3	2026-11-12 01:16:15.00044
179	179	5	2	2026-11-12 01:16:15.005302
180	180	4	2	2026-11-12 01:16:15.010691
181	181	10	4	2026-11-12 01:16:15.015426
182	182	8	3	2026-11-12 01:16:15.020528
183	183	6	2	2026-11-12 01:16:15.027489
184	184	15	5	2026-11-12 01:16:15.032399
185	185	15	5	2026-11-12 01:16:15.037177
186	186	10	4	2026-11-12 01:16:15.042667
187	187	30	10	2026-11-12 01:16:15.047433
188	188	5	2	2026-11-12 01:16:15.052246
189	189	30	10	2026-11-12 01:16:15.057923
190	190	10	4	2026-11-12 01:16:15.062717
191	191	8	3	2026-11-12 01:16:15.067672
192	192	8	3	2026-11-12 01:16:15.072637
193	193	10	4	2026-11-12 01:16:15.077353
194	194	25	8	2026-11-12 01:16:15.082221
197	197	18	5	2026-12-04 10:24:59.970503
195	195	18	8	2026-12-06 15:00:54.480963
196	196	12	5	2026-12-08 10:24:13.729511
\.


--
-- Data for Name: products; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.products (product_id, category_id, supplier_id, product_name, sku, description, condition, selling_price, image_url, product_status) FROM stdin;
1	1	1	AMD Ryzen 5 5600	CPU-AMD-5600-NEW	6 Cores, 12 Threads, Up to 4.4 GHz Max Boost, Socket AM4, PCIe 4.0 support with Wraith Stealth Cooler.	New	529.00	https://images.unsplash.com/photo-1591799264318-7e6ef8ddb7ea?w=500&auto=format&fit=crop&q=60	Active
2	1	2	Intel Core i5-13400F	CPU-INT-13400F-NEW	10 Cores (6P + 4E), 16 Threads, Up to 4.6 GHz, LGA1700 socket, Discrete graphics required.	New	799.00	https://images.unsplash.com/photo-1555680202-c86f0e12f086?w=500&auto=format&fit=crop&q=60	Active
3	2	4	NVIDIA GeForce RTX 3060 12GB (Used)	GPU-NV-3060-USED-01	Tested 100% stress pass (FurMark & 3DMark). 12GB GDDR6 VRAM, Ray Tracing, DLSS. 1-Month Store Warranty.	Used	980.00	https://images.unsplash.com/photo-1587202372775-e229f172b9d7?w=500&auto=format&fit=crop&q=60	Active
4	2	1	NVIDIA GeForce RTX 4060 8GB GDDR6	GPU-NV-4060-NEW	Ada Lovelace architecture, DLSS 3 Frame Generation, 8GB GDDR6, 115W low TDP, brand new with 3-year warranty.	New	1399.00	https://images.unsplash.com/photo-1591488320449-011701bb6704?w=500&auto=format&fit=crop&q=60	Active
5	3	3	MSI B550M PRO-VDH WIFI	MB-MSI-B550M-NEW	Micro-ATX Socket AM4, PCIe 4.0, Dual M.2 slots, Built-in Wi-Fi and Bluetooth, Core Boost technology.	New	449.00	https://images.unsplash.com/photo-1518770660439-4636190af475?w=500&auto=format&fit=crop&q=60	Active
6	4	2	Kingston FURY Beast 16GB (2x8GB) DDR4 3200MHz	RAM-KST-16GB-3200-NEW	High-performance low-profile heat spreader, Intel XMP 2.0 ready, AMD Ryzen compatible, Lifetime warranty.	New	165.00	https://images.unsplash.com/photo-1562976540-1502c2145186?w=500&auto=format&fit=crop&q=60	Active
7	4	4	Corsair Vengeance LPX 16GB DDR4 3200MHz (Used)	RAM-COR-16GB-USED-02	Trade-in memory stick, MemTest86 verified error-free. 1-Month Store Warranty.	Used	115.00	https://images.unsplash.com/photo-1562976540-1502c2145186?w=500&auto=format&fit=crop&q=60	Active
8	5	1	Kingston NV2 1TB PCIe 4.0 NVMe M.2 SSD	SSD-KST-NV2-1TB-NEW	Gen 4x4 NVMe PCIe performance, speeds up to 3500MB/s Read, 2100MB/s Write. 3-Year official warranty.	New	289.00	https://images.unsplash.com/photo-1597872200969-2b65d56bd16b?w=500&auto=format&fit=crop&q=60	Active
9	6	3	FSP HV PRO 650W 80 PLUS Bronze	PSU-FSP-650W-NEW	True 650W continuous output, 80 PLUS Bronze certified 85% efficiency, 120mm quiet fan, flat black cables.	New	239.00	https://images.unsplash.com/photo-1587202372634-32705e3bf49c?w=500&auto=format&fit=crop&q=60	Active
10	7	1	Thermal Grizzly Kryonaut Thermal Paste (1g)	ACC-TG-KRYO-1G-NEW	Extremely high thermal conductivity (12.5 W/mk), ideal for CPU delidding and custom PC building.	New	38.00	https://images.unsplash.com/photo-1544716278-ca5e3f4abd8c?w=500&auto=format&fit=crop&q=60	Active
11	6	4	Corsair CV550 550W 80 PLUS Bronze (Used)	PSU-COR-CV550-USED	Clean power supply tested with voltage meter. Clean fan and capacitors. 1-Month Store Warranty.	Used	130.00	https://images.unsplash.com/photo-1587202372634-32705e3bf49c?w=500&auto=format&fit=crop&q=60	Active
12	8	4	ASUS GTX 1660 SUPER 6GB GAMING OC (Used)	GPU-ASUS-1660S-USED	ASUS GTX 1660 SUPER 6GB GAMING OC. Tested 100% — stress & FurMark pass. 1-Month Store Warranty.	Used	599.00	\N	Active
13	8	4	ZOTAC GAMING RTX 2060 6GB TWIN EDGE (Used)	GPU-ZTC-2060-USED	ZOTAC RTX 2060 6GB TWIN EDGE. Ray Tracing, DLSS. Tested & verified. 1-Month Store Warranty.	Used	699.00	\N	Active
14	8	4	MSI RTX 2060 SUPER 8GB VENTUS 2X (Used)	GPU-MSI-2060S-USED	MSI RTX 2060 SUPER 8GB VENTUS 2X. 8GB GDDR6 VRAM. Tested. 1-Month Store Warranty.	Used	699.00	\N	Active
15	8	4	PNY RTX 3060 8GB VERTO (Used)	GPU-PNY-3060-USED	PNY RTX 3060 8GB VERTO. DLSS, Ray Tracing. Tested. 1-Month Store Warranty.	Used	899.00	\N	Active
16	8	4	COLORFUL RTX 3060TI 8GB NB-V (Used)	GPU-COL-3060TI-USED	COLORFUL RTX 3060TI 8GB NB-V. Tested. 1-Month Store Warranty.	Used	1249.00	\N	Active
17	8	4	GIGABYTE RTX 2080TI 11GB GAMING OC (Used)	GPU-GBT-2080TI-USED	GIGABYTE RTX 2080TI 11GB GAMING OC. 11GB GDDR6X. Tested. 1-Month Store Warranty.	Used	1249.00	\N	Active
18	8	4	PALIT RTX 3070TI 8GB GAMING PRO (Used)	GPU-PLT-3070TI-USED	PALIT RTX 3070TI 8GB GAMING PRO. Tested. 1-Month Store Warranty.	Used	1599.00	\N	Active
19	8	4	ZOTAC GAMING RTX 4060TI 8GB TWIN EDGE (Used)	GPU-ZTC-4060TI-USED	ZOTAC RTX 4060TI 8GB TWIN EDGE. Ada Lovelace, DLSS 3. Tested. 1-Month Store Warranty.	Used	1799.00	\N	Active
20	8	4	COLORFUL RTX 5060 8GB GAMING DUO (Used)	GPU-COL-5060-USED	COLORFUL RTX 5060 8GB GAMING DUO. Blackwell arch. Tested. 1-Month Store Warranty.	Used	1899.00	\N	Active
21	8	4	GIGABYTE RTX 4080 16GB GAMING OC (Used)	GPU-GBT-4080-USED	GIGABYTE RTX 4080 16GB GAMING OC. 16GB GDDR6X. Tested. 1-Month Store Warranty.	Used	4899.00	\N	Active
22	8	1	ARKTEK GTX 1660 SUPER 6GB	GPU-ARK-1660S-NEW	ARKTEK GTX 1660 SUPER 6GB. Brand new, box sealed. Great for 1080p gaming.	New	999.00	\N	Active
23	8	1	ARKTEK RTX 2060 SUPER 8GB	GPU-ARK-2060S-NEW	ARKTEK RTX 2060 SUPER 8GB. Brand new. Ray Tracing, DLSS support.	New	1399.00	\N	Active
24	8	1	COLORFUL RTX 5050 8GB GAMING DUO	GPU-COL-5050-NEW	COLORFUL RTX 5050 8GB GAMING DUO. Blackwell, DLSS 4, brand new.	New	1699.00	\N	Active
25	8	1	GIGABYTE RTX 5060 8GB GAMING OC	GPU-GBT-5060-NEW	GIGABYTE RTX 5060 8GB GAMING OC. Blackwell, DLSS 4, brand new.	New	2199.00	\N	Active
26	8	1	PALIT RTX 5060 8GB INFINITY 2 OC	GPU-PLT-5060-NEW	PALIT RTX 5060 8GB INFINITY 2 OC. Blackwell, brand new.	New	2099.00	\N	Active
27	9	1	AMD Ryzen 5 5500	CPU-AMD-5500-NEW	AMD Ryzen 5 5500, 6C/12T, up to 4.2GHz, Socket AM4, PCIe 3.0.	New	439.00	\N	Active
28	9	1	AMD Ryzen 5 5600X	CPU-AMD-5600X-NEW	AMD Ryzen 5 5600X, 6C/12T, up to 4.6GHz, Socket AM4, PCIe 4.0 with Wraith Stealth.	New	649.00	\N	Active
29	9	1	AMD Ryzen 7 5700X	CPU-AMD-5700X-NEW	AMD Ryzen 7 5700X, 8C/16T, up to 4.6GHz, Socket AM4, PCIe 4.0.	New	749.00	\N	Active
30	9	1	AMD Ryzen 9 3900X	CPU-AMD-3900X-NEW	AMD Ryzen 9 3900X, 12C/24T, up to 4.6GHz, Socket AM4, PCIe 4.0 with Wraith Prism.	New	599.00	\N	Active
31	9	1	AMD Ryzen 5 7500F	CPU-AMD-7500F-NEW	AMD Ryzen 5 7500F, 6C/12T, up to 5.0GHz, Socket AM5, PCIe 5.0, DDR5.	New	549.00	\N	Active
32	9	1	AMD Ryzen 5 7600X	CPU-AMD-7600X-NEW	AMD Ryzen 5 7600X, 6C/12T, up to 5.3GHz, Socket AM5, PCIe 5.0.	New	749.00	\N	Active
33	9	1	AMD Ryzen 7 9700X	CPU-AMD-9700X-NEW	AMD Ryzen 7 9700X, 8C/16T, up to 5.5GHz, Socket AM5, Zen 5 architecture.	New	1099.00	\N	Active
34	9	1	AMD Ryzen 7 7800X3D	CPU-AMD-7800X3D-NEW	AMD Ryzen 7 7800X3D, 8C/16T, up to 5.0GHz, 3D V-Cache, top gaming CPU for AM5.	New	1449.00	\N	Active
35	9	1	AMD Ryzen 7 9800X3D	CPU-AMD-9800X3D-NEW	AMD Ryzen 7 9800X3D, 8C/16T, up to 5.7GHz, Zen 5 + 3D V-Cache, ultimate gaming CPU.	New	1999.00	\N	Active
36	9	2	Intel Core i5-11400F	CPU-INT-11400F-NEW	Intel Core i5-11400F, 6C/12T, up to 4.4GHz, LGA1200, requires discrete GPU.	New	299.00	\N	Active
37	9	2	Intel Core i5-12400F	CPU-INT-12400F-NEW	Intel Core i5-12400F, 6C/12T, up to 4.4GHz, LGA1700, DDR4/DDR5, requires discrete GPU.	New	449.00	\N	Active
38	9	2	Intel Core i5-14400F	CPU-INT-14400F-NEW	Intel Core i5-14400F, 10C/16T, up to 4.7GHz, LGA1700, requires discrete GPU.	New	649.00	\N	Active
39	9	2	Intel Ultra 7 270K Plus	CPU-INT-U7-270K-NEW	Intel Core Ultra 7 270K, Arrow Lake, up to 5.2GHz, LGA1851, DDR5.	New	1699.00	\N	Active
40	10	3	MSI A520M-A PRO	MB-MSI-A520M-PRO-NEW	MSI A520M-A PRO, Micro-ATX, Socket AM4, DDR4, PCIe 3.0, USB 3.2 Gen1.	New	269.00	\N	Active
41	10	3	MSI B550M-A PRO	MB-MSI-B550M-PRO-NEW	MSI B550M-A PRO, Micro-ATX, Socket AM4, DDR4, PCIe 4.0, Dual M.2.	New	379.00	\N	Active
42	10	3	ASRock A520M/AC	MB-ASR-A520M-AC-NEW	ASRock A520M/AC, Micro-ATX, AM4, DDR4, built-in WiFi & Bluetooth.	New	299.00	\N	Active
43	10	3	GIGABYTE B550M DS3H AC R2	MB-GBT-B550M-DS3H-NEW	GIGABYTE B550M DS3H AC R2, Micro-ATX, AM4, DDR4, PCIe 4.0, WiFi & BT.	New	490.00	\N	Active
44	10	3	GIGABYTE X570I AORUS PRO WIFI	MB-GBT-X570I-AORUS-NEW	GIGABYTE X570I AORUS PRO WIFI, Mini-ITX, AM4, DDR4, PCIe 4.0, WiFi 6.	New	649.00	\N	Active
45	10	3	COLORFUL A520M-K	MB-COL-A520M-K-NEW	COLORFUL A520M-K, Micro-ATX, AM4, DDR4, budget entry-level board.	New	249.00	\N	Active
46	10	3	COLORFUL CVN B550M GAMING FROZEN V15	MB-COL-B550M-FRZ-NEW	COLORFUL CVN B550M GAMING FROZEN V15, Micro-ATX, AM4, DDR4, PCIe 4.0, ARGB.	New	479.00	\N	Active
47	10	3	ASUS PRIME B550M-K ARGB	MB-ASUS-B550M-K-NEW	ASUS PRIME B550M-K ARGB, Micro-ATX, AM4, DDR4, PCIe 4.0, Dual M.2.	New	445.00	\N	Active
48	10	3	MSI PRO A620AM-B EVO	MB-MSI-A620AM-EVO-NEW	MSI PRO A620AM-B EVO, Micro-ATX, AM5, DDR5, PCIe 5.0, budget AM5 board.	New	379.00	\N	Active
49	10	3	MSI B650M-A PRO WIFI	MB-MSI-B650M-PRO-NEW	MSI B650M-A PRO WIFI, Micro-ATX, AM5, DDR5, PCIe 5.0, WiFi 6E.	New	599.00	\N	Active
50	10	3	MSI MAG B850 TOMAHAWK MAX WIFI	MB-MSI-B850-TMH-NEW	MSI MAG B850 TOMAHAWK MAX WIFI, ATX, AM5, DDR5, PCIe 5.0, WiFi 7.	New	999.00	\N	Active
51	10	3	ASRock B650M-H/M.2+ WIFI	MB-ASR-B650M-H-NEW	ASRock B650M-H/M.2+ WIFI, Micro-ATX, AM5, DDR5, PCIe 5.0, WiFi 6.	New	529.00	\N	Active
52	10	3	ASRock B850M-X WIFI	MB-ASR-B850M-X-NEW	ASRock B850M-X WIFI, Micro-ATX, AM5, DDR5, PCIe 5.0, WiFi 7.	New	630.00	\N	Active
53	10	3	GIGABYTE B650M GAMING WIFI	MB-GBT-B650M-GM-NEW	GIGABYTE B650M GAMING WIFI, Micro-ATX, AM5, DDR5, PCIe 5.0, WiFi 6E.	New	555.00	\N	Active
54	10	3	GIGABYTE B850M FORCE WIFI V2	MB-GBT-B850M-FRC-NEW	GIGABYTE B850M FORCE WIFI V2, Micro-ATX, AM5, DDR5, PCIe 5.0, WiFi 7.	New	645.00	\N	Active
55	10	3	GIGABYTE X870 EAGLE WIFI7	MB-GBT-X870-EAGLE-NEW	GIGABYTE X870 EAGLE WIFI7, ATX, AM5, DDR5, PCIe 5.0, WiFi 7, premium X870 platform.	New	899.00	\N	Active
56	10	3	ASUS TUF B850M-PLUS WIFI7	MB-ASUS-B850M-TUF-NEW	ASUS TUF B850M-PLUS WIFI7, Micro-ATX, AM5, DDR5, PCIe 5.0, WiFi 7.	New	899.00	\N	Active
57	10	3	ASUS TUF B850M-PLUS WIFI7 WHITE	MB-ASUS-B850M-TUF-WHT	ASUS TUF B850M-PLUS WIFI7 (White Edition), Micro-ATX, AM5, DDR5, PCIe 5.0, WiFi 7.	New	949.00	\N	Active
58	10	3	COLORFUL CVN B850I GAMING FROZEN V15	MB-COL-B850I-FRZ-NEW	COLORFUL CVN B850I GAMING FROZEN V15, Mini-ITX, AM5, DDR5, PCIe 5.0.	New	749.00	\N	Active
59	10	3	ASUS TUF GAMING Z490-PLUS WIFI	MB-ASUS-Z490-TUF-NEW	ASUS TUF GAMING Z490-PLUS WIFI, ATX, LGA1200, DDR4, PCIe 3.0, WiFi 6.	New	399.00	\N	Active
60	10	3	COLORFUL H610I SMART WIFI V20	MB-COL-H610I-NEW	COLORFUL H610I SMART WIFI V20, Mini-ITX, LGA1700, DDR4, WiFi.	New	499.00	\N	Active
61	10	3	ASRock H610M-HDV/M.2 D5	MB-ASR-H610M-D5-NEW	ASRock H610M-HDV/M.2 D5, Micro-ATX, LGA1700, DDR5, budget Intel DDR5 board.	New	299.00	\N	Active
62	10	3	COLORFUL CVN Z790D5 GAMING PRO	MB-COL-Z790-D5-NEW	COLORFUL CVN Z790D5 GAMING PRO, ATX, LGA1700, DDR5, PCIe 5.0, ARGB.	New	599.00	\N	Active
63	10	3	MSI MPG B760I EDGE WIFI ITX	MB-MSI-B760I-EDGE-NEW	MSI MPG B760I EDGE WIFI, Mini-ITX, LGA1700, DDR5, PCIe 5.0, WiFi 6E.	New	599.00	\N	Active
64	10	3	ASUS TUF GAMING Z790-PRO WIFI	MB-ASUS-Z790-TUF-NEW	ASUS TUF GAMING Z790-PRO WIFI, ATX, LGA1700, DDR5, PCIe 5.0, WiFi 6E.	New	899.00	\N	Active
65	10	3	GIGABYTE B860M EAGLE WIFI6E	MB-GBT-B860M-EAGLE-NEW	GIGABYTE B860M EAGLE WIFI6E, Micro-ATX, LGA1851, DDR5, PCIe 5.0, WiFi 6E.	New	660.00	\N	Active
66	10	3	MSI PRO B860M-A WIFI	MB-MSI-B860M-A-NEW	MSI PRO B860M-A WIFI, Micro-ATX, LGA1851, DDR5, PCIe 5.0, WiFi 6E.	New	760.00	\N	Active
67	11	1	Netac 256GB 2.5" SATA SSD	SSD-NTC-256-SATA-NEW	Netac 256GB 2.5" SATA SSD, up to 540MB/s read. Great budget OS drive.	New	209.00	\N	Active
68	11	1	AGI 256GB 2.5" SATA SSD	SSD-AGI-256-SATA-NEW	AGI 256GB 2.5" SATA SSD, up to 520MB/s read.	New	219.00	\N	Active
69	11	1	Kingston A400 480GB 2.5" SATA SSD	SSD-KST-480-SATA-NEW	Kingston A400 480GB SATA SSD, up to 500MB/s read, 450MB/s write.	New	379.00	\N	Active
70	11	1	AGI 512GB 2.5" SATA SSD	SSD-AGI-512-SATA-NEW	AGI 512GB 2.5" SATA SSD.	New	379.00	\N	Active
71	11	1	Addlink S20 1TB 2.5" SATA SSD	SSD-ADD-1TB-SATA-NEW	Addlink S20 1TB SATA SSD, up to 560MB/s read. High capacity SATA drive.	New	609.00	\N	Active
72	11	1	Netac 256GB NVMe SSD	SSD-NTC-256-NVME-NEW	Netac 256GB M.2 NVMe SSD, PCIe 3.0, up to 2100MB/s read.	New	249.00	\N	Active
73	11	1	PNY CS1031 500GB NVMe SSD	SSD-PNY-500-NVME-NEW	PNY CS1031 500GB M.2 NVMe SSD, PCIe 3.0.	New	435.00	\N	Active
74	11	1	Kingston NV3 500GB NVMe Gen4 SSD	SSD-KST-500-NVME-GEN4-NEW	Kingston NV3 500GB M.2 NVMe SSD, PCIe 4.0, up to 3500MB/s read.	New	449.00	\N	Active
75	11	1	Samsung 990 Pro 1TB NVMe SSD	SSD-SAM-1TB-990PRO-NEW	Samsung 990 Pro 1TB M.2 NVMe SSD, PCIe 4.0, up to 7450MB/s read. Available with 1M/3M/6M warranty options (RM529/RM579/RM629).	New	529.00	\N	Active
76	12	4	500GB HDD	HDD-500GB-USED	500GB 2.5" Hard Disk Drive. Tested. Great for secondary storage.	Used	40.00	\N	Active
77	4	1	Fanxiang UD02R 8GB DDR4 3200MHz	RAM-FXG-8G-DDR4-NEW	Fanxiang UD02R 8GB DDR4 3200MHz desktop RAM.	New	299.00	\N	Active
78	4	1	Corsair Vengeance RGB 8GBx2 DDR4 3200MHz	RAM-COR-16G-RGB-DDR4-NEW	Corsair Vengeance RGB 16GB (2x8GB) DDR4 3200MHz. RGB lighting, XMP 2.0.	New	449.00	\N	Active
79	4	1	Adata XPG D35G RGB 8GB DDR4 3200MHz	RAM-ADA-8G-D35G-DDR4-NEW	Adata XPG D35G RGB 8GB DDR4 3200MHz. RGB, XMP 2.0.	New	249.00	\N	Active
80	4	1	Adata XPG D41 RGB 8GBx2 DDR4 3200MHz	RAM-ADA-16G-D41-DDR4-NEW	Adata XPG D41 RGB 16GB (2x8GB) DDR4 3200MHz. RGB, XMP 2.0.	New	449.00	\N	Active
81	4	1	Adata XPG D50 RGB 8GBx2 DDR4 3200MHz White	RAM-ADA-16G-D50-DDR4-WHT	Adata XPG D50 RGB 16GB (2x8GB) DDR4 3200MHz, White edition.	New	449.00	\N	Active
82	4	1	SK Hynix 16GB DDR4 3200MHz	RAM-SKH-16G-DDR4-NEW	SK Hynix 16GB DDR4 3200MHz desktop RAM.	New	399.00	\N	Active
83	4	1	Patriot Viper RGB 8GBx2 DDR4 3200MHz	RAM-PAT-16G-VIPER-DDR4-NEW	Patriot Viper RGB 16GB (2x8GB) DDR4 3200MHz. RGB, XMP 2.0.	New	449.00	\N	Active
84	4	1	Kingston HyperX 16GB DDR4 2666MHz	RAM-KST-16G-HX-2666-NEW	Kingston HyperX 16GB DDR4 2666MHz desktop RAM.	New	379.00	\N	Active
85	4	1	Klevv Cras V RGB 32GB DDR5 6000MT/s CL30	RAM-KLV-32G-DDR5-NEW	Klevv Cras V RGB 32GB DDR5 6000MT/s CL30. High-performance DDR5.	New	2099.00	\N	Active
86	4	1	Kingston Fury Beast RGB 8GBx2 DDR5 5600MT/s	RAM-KST-16G-FRBST-DDR5-NEW	Kingston Fury Beast RGB 16GB (2x8GB) DDR5 5600MT/s.	New	999.00	\N	Active
87	4	1	Corsair Vengeance RGB 16GB DDR5 6000MT/s CL36	RAM-COR-16G-RGB-DDR5-NEW	Corsair Vengeance RGB 16GB DDR5 6000MT/s CL36.	New	1199.00	\N	Active
88	4	1	Patriot 16GBx2 DDR5 6400MT/s CL34	RAM-PAT-32G-DDR5-NEW	Patriot 32GB (2x16GB) DDR5 6400MT/s CL34. High-speed DDR5 kit.	New	1999.00	\N	Active
89	4	1	Acer SD100 8GB DDR4 3200MHz SODIMM	RAM-ACR-8G-SD100-SODIMM-NEW	Acer SD100 8GB DDR4 3200MHz SODIMM for laptops.	New	299.00	\N	Active
90	4	1	SSTC 16GB DDR4 3200MHz SODIMM	RAM-SST-16G-SODIMM-NEW	SSTC 16GB DDR4 3200MHz SODIMM for laptops.	New	549.00	\N	Active
91	4	1	Kingston Fury Impact 32GB DDR4 3200MHz SODIMM	RAM-KST-32G-SODIMM-NEW	Kingston Fury Impact 32GB DDR4 3200MHz SODIMM for laptops.	New	799.00	\N	Active
92	4	1	Samsung 8GB DDR5 5200MHz SODIMM	RAM-SAM-8G-DDR5-SODIMM-NEW	Samsung 8GB DDR5 5200MHz SODIMM for DDR5 laptops.	New	449.00	\N	Active
93	13	1	Gamdias Aura GP750 80+ 750W	PSU-GMD-750W-NEW	Gamdias Aura GP750 750W 80+ certified PSU.	New	179.00	\N	Active
94	13	1	Gigabyte P550SS 80+ Silver 550W	PSU-GBT-P550SS-NEW	Gigabyte P550SS 550W 80+ Silver certified PSU.	New	185.00	\N	Active
95	13	1	Gigabyte P650SS 80+ Silver 650W	PSU-GBT-P650SS-NEW	Gigabyte P650SS 650W 80+ Silver certified PSU.	New	215.00	\N	Active
96	13	1	Thermaltake Smart BX3 750W 80+ Bronze	PSU-TTK-BX3-750W-NEW	Thermaltake Smart BX3 750W 80+ Bronze PSU.	New	230.00	\N	Active
97	13	1	Deepcool PFX 500W 80+ Bronze	PSU-DPC-PFX-500W-NEW	Deepcool PFX 500W 80+ Bronze PSU.	New	169.00	\N	Active
98	13	1	Slevnergy Quantum 500W 80+	PSU-SLV-Q500W-NEW	Slevnergy Quantum 500W 80+ PSU. Budget pick.	New	125.00	\N	Active
99	13	1	Slevnergy Quantum 600W 80+	PSU-SLV-Q600W-NEW	Slevnergy Quantum 600W 80+ PSU.	New	145.00	\N	Active
100	13	1	Slevnergy Inspire 1000W 80+ Gold ATX3.1	PSU-SLV-1000W-GOLD-NEW	Slevnergy Inspire 1000W 80+ Gold ATX3.1 PSU. High-wattage for flagship builds.	New	580.00	\N	Active
101	13	1	1st Player ACK 500W 80+	PSU-1ST-ACK-500W-NEW	1st Player ACK 500W 80+ PSU.	New	165.00	\N	Active
102	13	1	1st Player DK6.0 Premium 600W 80+ Bronze Full Modular	PSU-1ST-DK6-600W-NEW	1st Player DK6.0 Premium 600W 80+ Bronze, Full Modular PSU.	New	200.00	\N	Active
103	13	1	1st Player Steampunk 850W 80+ Gold Full Modular	PSU-1ST-SPK-850W-NEW	1st Player Steampunk 850W 80+ Gold, Full Modular PSU.	New	349.00	\N	Active
104	13	1	Aigo AP550W 80+ White	PSU-AIG-550W-WHT-NEW	Aigo AP550W 80+ White PSU. White coloured for white builds.	New	165.00	\N	Active
105	13	1	FSP VIC WD 650W 80+	PSU-FSP-VIC-WD-650W-NEW	FSP VIC WD 650W 80+ PSU.	New	175.00	\N	Active
106	13	1	FSP VIC BD 650W 80+ Bronze ATX3.1	PSU-FSP-VIC-BD-650W-NEW	FSP VIC BD 650W 80+ Bronze ATX3.1 PSU.	New	205.00	\N	Active
107	13	1	FSP VIC GD 850W 80+ Gold ATX3.1 PCIE5.0	PSU-FSP-VIC-GD-850W-NEW	FSP VIC GD 850W 80+ Gold ATX3.1 PCIE5.0 PSU. For high-end builds.	New	350.00	\N	Active
108	13	1	FSP Dagger Pro SFX 650W 80+ Gold	PSU-FSP-DGR-SFX-650W-NEW	FSP Dagger Pro SFX 650W 80+ Gold PSU. Compact SFX form factor for ITX builds.	New	200.00	\N	Active
109	13	1	Cooler Master V750 SFX Gold	PSU-CM-V750-SFX-NEW	Cooler Master V750 SFX Gold 750W PSU. Fully modular, SFX form factor.	New	299.00	\N	Active
110	14	1	Tecware VXO M + 3 ARGB Fan	CASE-TW-VXOM-NEW	Tecware VXO M Micro-ATX case, includes 3x ARGB fans.	New	135.00	\N	Active
111	14	1	Tecware Neo M3+ + 3 ARGB Fan	CASE-TW-NEOM3-NEW	Tecware Neo M3+ Micro-ATX case, includes 3x ARGB fans.	New	135.00	\N	Active
112	14	1	Tecware Aero M TG + 4 ARGB Fan	CASE-TW-AEROM-NEW	Tecware Aero M TG Micro-ATX tempered glass case, includes 4x ARGB fans.	New	145.00	\N	Active
113	14	1	Tecware Timber M + 3 Fan	CASE-TW-TMBR-NEW	Tecware Timber M wood-panel Micro-ATX case, includes 3 fans.	New	169.00	\N	Active
114	14	1	Tecware Vertex TG + 6 ARGB Fan	CASE-TW-VRTX-NEW	Tecware Vertex TG Mid-Tower tempered glass case, includes 6x ARGB fans.	New	205.00	\N	Active
115	14	1	Tecware VXN+ + 6 ARGB Fan	CASE-TW-VXNP-NEW	Tecware VXN+ Mid-Tower case, includes 6x ARGB fans.	New	209.00	\N	Active
116	14	1	Formula V Air Mesh G5 + 5 ARGB Fan	CASE-FV-G5-NEW	Formula V Air Mesh G5 case with mesh front panel, includes 5x ARGB fans.	New	189.00	\N	Active
117	14	1	Formula V Crystal Z6M + 6 ARGB Fan	CASE-FV-Z6M-NEW	Formula V Crystal Z6M panoramic glass case. Available in Black and White. Includes 6x ARGB fans.	New	259.00	\N	Active
118	14	1	Jonsbo C6 + 3 ARGB Fan	CASE-JNB-C6-NEW	Jonsbo C6 Micro-ATX case. Available in Black and White. Includes 3x ARGB fans.	New	198.00	\N	Active
119	14	1	FSP S190-WA + 5 ARGB Fan White	CASE-FSP-S190-WHT-NEW	FSP S190-WA White edition case, includes 5x ARGB fans.	New	195.00	\N	Active
120	14	1	Deepcool CG330 + 3 ARGB Fan White	CASE-DPC-CG330-WHT-NEW	Deepcool CG330 White case, includes 3x ARGB fans.	New	229.00	\N	Active
121	14	1	Slevcase Nexis + 3 ARGB Fan	CASE-SLV-NEXIS-NEW	Slevcase Nexis case. Available in Black and White. Includes 3x ARGB fans.	New	135.00	\N	Active
122	14	1	Slevcase Lumira + 3 ARGB Fan	CASE-SLV-LUMIRA-NEW	Slevcase Lumira case. Available in Black and White. Includes 3x ARGB fans.	New	219.00	\N	Active
123	14	1	NZXT S5 RGB + 3 ARGB Fan	CASE-NZXT-S5-RGB-NEW	NZXT S5 RGB Mid-Tower case. Available in Black and White. Includes 3x ARGB fans.	New	235.00	\N	Active
124	15	1	ID-Cooling SE-214-XT ARGB Cooler	COOL-IDC-SE214XT-NEW	ID-Cooling SE-214-XT ARGB air cooler. 4 heatpipes, 120mm ARGB fan.	New	99.00	\N	Active
125	15	1	ID-Cooling Frozn A410 TD Digital Cooler Black	COOL-IDC-A410-BLK-NEW	ID-Cooling Frozn A410 TD Digital CPU cooler, Black edition.	New	119.00	\N	Active
126	15	1	ID-Cooling Frozn A620 Pro SE ARGB Cooler White	COOL-IDC-A620-WHT-NEW	ID-Cooling Frozn A620 Pro SE ARGB CPU cooler, White edition. Dual tower.	New	159.00	\N	Active
127	15	1	DeepCool AK620 G2 Wooden Air Cooler White	COOL-DPC-AK620-WHT-NEW	DeepCool AK620 G2 Wooden air cooler, White edition. Premium dual-tower design.	New	259.00	\N	Active
128	15	1	Aigo Darkflash ICE 200 Pro RGB Cooler	COOL-AIG-ICE200-NEW	Aigo Darkflash ICE 200 Pro RGB CPU cooler. Budget pick.	New	59.00	\N	Active
129	15	1	Cooler Master Hyper 212 ARGB Cooler	COOL-CM-H212-ARGB-NEW	Cooler Master Hyper 212 ARGB. Classic reliable single-tower cooler.	New	89.00	\N	Active
130	15	1	Super Flower Cooldex ST4 ARGB Cooler	COOL-SF-ST4-ARGB-NEW	Super Flower Cooldex ST4 ARGB CPU cooler.	New	89.00	\N	Active
131	15	1	Thermalright AXP90-X53 Low Profile Cooler	COOL-TRL-AXP90-NEW	Thermalright AXP90-X53 low profile CPU cooler. Ideal for SFF/ITX builds.	New	129.00	\N	Active
132	15	1	Aigo Darkflash Twister DX-240 ARGB Liquid Cooler White	COOL-AIG-DX240-WHT-NEW	Aigo Darkflash Twister DX-240 240mm ARGB AIO liquid cooler, White.	New	159.00	\N	Active
133	15	1	Thermalright Aqua Elite 240 ARGB Liquid Cooler White	COOL-TRL-AE240-WHT-NEW	Thermalright Aqua Elite 240 ARGB 240mm AIO liquid cooler, White.	New	179.00	\N	Active
134	15	1	Cooler Master Elite 240 ARGB Liquid Cooler	COOL-CM-E240-ARGB-NEW	Cooler Master Elite 240 ARGB 240mm AIO liquid cooler.	New	199.00	\N	Active
135	15	1	ID-Cooling FX240 LCD ARGB Liquid Cooler Black	COOL-IDC-FX240-BLK-NEW	ID-Cooling FX240 LCD ARGB 240mm AIO cooler, Black. LCD display on pump head.	New	249.00	\N	Active
136	15	1	ID-Cooling FX360 INF ARGB Liquid Cooler Black	COOL-IDC-FX360-BLK-NEW	ID-Cooling FX360 INF ARGB 360mm AIO cooler, Black.	New	299.00	\N	Active
137	15	1	Lovingcool DP240-01 LCD ARGB Liquid Cooler Black	COOL-LVC-DP240-BLK-NEW	Lovingcool DP240-01 LCD ARGB 240mm AIO cooler, Black.	New	245.00	\N	Active
138	15	1	Lovingcool DP360-01 LCD ARGB Liquid Cooler Black	COOL-LVC-DP360-BLK-NEW	Lovingcool DP360-01 LCD ARGB 360mm AIO cooler, Black.	New	299.00	\N	Active
139	15	1	Deepcool LE500 240 ARGB Liquid Cooler Black	COOL-DPC-LE500-BLK-NEW	Deepcool LE500 240 ARGB 240mm AIO liquid cooler, Black.	New	189.00	\N	Active
140	16	2	ViewSonic VA27G1-H 27" FHD 144Hz IPS	MON-VS-VA27G1-NEW	ViewSonic VA27G1-H 27-inch FHD (1920x1080) 144Hz IPS gaming monitor.	New	439.00	\N	Active
141	16	2	ViewSonic VA24G1-H 24" FHD 144Hz IPS	MON-VS-VA24G1-NEW	ViewSonic VA24G1-H 24-inch FHD (1920x1080) 144Hz IPS gaming monitor.	New	339.00	\N	Active
142	16	2	ViewSonic VA22E2-H 22" FHD 100Hz IPS	MON-VS-VA22E2-NEW	ViewSonic VA22E2-H 22-inch FHD (1920x1080) 100Hz IPS monitor.	New	269.00	\N	Active
143	17	1	TRILLIONX USB Magic Fan (For Laptop & Router)	FAN-TRX-USB-MAGIC-NEW	TRILLIONX USB Magic Fan for laptop and router cooling.	New	69.00	\N	Active
144	17	1	TRILLIONX Magic Fans Box 4pcs	FAN-TRX-MAGIC-4PCS-NEW	TRILLIONX Magic Fans Box set of 4pcs.	New	50.00	\N	Active
145	17	1	TRILLIONX Double Layer LED Fan Box 4pcs	FAN-TRX-LED-4PCS-NEW	TRILLIONX Double Layer LED Fan 4pcs. Available in Blue/Red/White/Purple/Green.	New	55.00	\N	Active
146	17	1	TRILLIONX Luna ARGB Magic Fan Box Set 4pcs	FAN-TRX-LUNA-4PCS-NEW	TRILLIONX Luna ARGB Magic Fan box set of 4pcs.	New	75.00	\N	Active
147	17	1	TRILLIONX UFO Magic Fan Box 4pcs	FAN-TRX-UFO-4PCS-NEW	TRILLIONX UFO Magic Fan box set of 4pcs.	New	98.00	\N	Active
148	17	1	TRILLIONX Crystal Autosync Fan Box 4pcs	FAN-TRX-CRYSTAL-4PCS-NEW	TRILLIONX Crystal Autosync ARGB Fan box set of 4pcs.	New	69.00	\N	Active
149	17	1	ARGB Case Fan	FAN-ARGB-CASE-NEW	Generic ARGB 120mm case fan. Compatible with all standard motherboard ARGB headers.	New	21.00	\N	Active
150	23	1	TRILLIONX Doubleshot Mechanical Keyboard ABS Keycap	KYCAP-TRX-ABS-NEW	TRILLIONX Doubleshot ABS Keycap set. Available in Black/Green/Grey/Orange/Pink/Purple/Red/Sky Blue/White/Yellow/Coffee.	New	15.00	\N	Active
151	18	1	Marvo Gaming CM310 3-In-1 Gaming Combo Black	KB-MARVO-CM310-BLK-NEW	Marvo Gaming CM310 3-In-1 Gaming Combo (Keyboard + Mouse + Headset), Black.	New	90.00	\N	Active
152	18	1	Marvo Gaming CM310 3-In-1 Gaming Combo White	KB-MARVO-CM310-WHT-NEW	Marvo Gaming CM310 3-In-1 Gaming Combo (Keyboard + Mouse + Headset), White.	New	95.00	\N	Active
153	18	1	Marvo Gaming KG933G Saber 61 Mechanical Keyboard	KB-MARVO-KG933G-NEW	Marvo Gaming KG933G Saber 61 Mechanical Keyboard, 60% layout.	New	79.00	\N	Active
154	18	1	Voicsky Pulse 75 Cloudy Tactile Dark	KB-VSK-P75-CLOUD-DRK-NEW	Voicsky Pulse 75 Cloudy Tactile Switch keyboard, Dark colourway. 75% layout.	New	169.00	\N	Active
155	18	1	Voicsky Pulse 75 Cloudy Tactile Lavender	KB-VSK-P75-CLOUD-LAV-NEW	Voicsky Pulse 75 Cloudy Tactile Switch keyboard, Lavender colourway. 75% layout.	New	169.00	\N	Active
156	18	1	Voicsky Pulse 75 Tone Linear Light	KB-VSK-P75-TONE-LGT-NEW	Voicsky Pulse 75 Tone Linear Switch keyboard, Light colourway. 75% layout.	New	169.00	\N	Active
157	18	1	Voicsky Pulse 96 Cloudy Tactile Aurora	KB-VSK-P96-CLOUD-AUR-NEW	Voicsky Pulse 96 Cloudy Tactile Switch keyboard, Aurora colourway. 96% layout.	New	189.00	\N	Active
158	18	1	Voicsky Pulse 96 Cloudy Tactile Forest	KB-VSK-P96-CLOUD-FOR-NEW	Voicsky Pulse 96 Cloudy Tactile Switch keyboard, Forest colourway. 96% layout.	New	189.00	\N	Active
159	18	1	Voicsky Echo 75 Cloudy Tactile Light	KB-VSK-E75-CLOUD-LGT-NEW	Voicsky Echo 75 Cloudy Tactile Switch keyboard, Light colourway. 75% gasket mount.	New	219.00	\N	Active
160	18	1	Voicsky Nimbus 65 Tone Linear Dark	KB-VSK-N65-TONE-DRK-NEW	Voicsky Nimbus 65 Tone Linear Switch keyboard, Dark colourway. 65% layout.	New	215.00	\N	Active
161	18	1	Voicsky Atmos 87 Tone Linear Dark	KB-VSK-A87-TONE-DRK-NEW	Voicsky Atmos 87 Tone Linear Switch keyboard, Dark colourway. TKL layout.	New	280.00	\N	Active
162	19	1	Marvo WM111 Wireless Mouse	MOUSE-MARVO-WM111-NEW	Marvo WM111 Wireless Mouse. Budget wireless mouse.	New	39.00	\N	Active
163	19	1	Marvo Gaming M292 White	MOUSE-MARVO-M292-WHT-NEW	Marvo Gaming M292 White wired gaming mouse.	New	40.00	\N	Active
164	19	1	Marvo Gaming M355 + G1 Gaming Combo	MOUSE-MARVO-M355G1-NEW	Marvo Gaming M355 + G1 Gaming Combo (Mouse + Mousepad).	New	45.00	\N	Active
165	19	1	Marvo Gaming M727 White Gaming Mouse	MOUSE-MARVO-M727-WHT-NEW	Marvo Gaming M727 White wired gaming mouse.	New	69.00	\N	Active
166	19	1	Marvo Gaming Fit Lite G1 Gaming Mouse Black	MOUSE-MARVO-FITG1-BLK-NEW	Marvo Gaming Fit Lite G1 Gaming Mouse, Black.	New	89.00	\N	Active
167	19	1	Marvo Gaming Fit Lite G1 Gaming Mouse White	MOUSE-MARVO-FITG1-WHT-NEW	Marvo Gaming Fit Lite G1 Gaming Mouse, White.	New	89.00	\N	Active
168	19	1	Marvo Gaming M803W Black Wireless Gaming Mouse	MOUSE-MARVO-M803W-BLK-NEW	Marvo Gaming M803W Wireless Gaming Mouse, Black.	New	65.00	\N	Active
169	19	1	Marvo Gaming M803W White/Blue Wireless Gaming Mouse	MOUSE-MARVO-M803W-WB-NEW	Marvo Gaming M803W Wireless Gaming Mouse, White/Blue colourway.	New	69.00	\N	Active
170	19	1	Fantech Hive UX2 Gaming Mouse	MOUSE-FT-HIVE-UX2-NEW	Fantech Hive UX2 wired gaming mouse.	New	129.00	\N	Active
171	19	2	AOC GM180B Wired Gaming Mouse	MOUSE-AOC-GM180B-NEW	AOC GM180B wired gaming mouse.	New	49.00	\N	Active
172	19	2	AOC GM190B Wired Gaming Mouse	MOUSE-AOC-GM190B-NEW	AOC GM190B wired gaming mouse.	New	49.00	\N	Active
173	19	2	AOC GM220B Wireless Gaming Mouse Black	MOUSE-AOC-GM220B-BLK-NEW	AOC GM220B Wireless Gaming Mouse, Black.	New	69.00	\N	Active
174	19	2	Acer Predator Cestus 327 Gaming Mouse	MOUSE-ACR-C327-NEW	Acer Predator Cestus 327 wired gaming mouse.	New	69.00	\N	Active
175	19	2	Acer Predator Cestus 330 Gaming Mouse	MOUSE-ACR-C330-NEW	Acer Predator Cestus 330 wired gaming mouse.	New	79.00	\N	Active
176	20	1	Marvo Gaming H8325 Pulz 30 Gaming Headset	HS-MARVO-H8325-NEW	Marvo Gaming H8325 Pulz 30 wired gaming headset.	New	59.00	\N	Active
177	20	1	Marvo Gaming H8326 Akari 40 Gaming Headset	HS-MARVO-H8326-NEW	Marvo Gaming H8326 Akari 40 wired gaming headset.	New	59.00	\N	Active
178	20	2	AOC ACG2510BK Wired RGB Gaming Headset Black	HS-AOC-ACG2510BK-NEW	AOC ACG2510BK Wired RGB Gaming Headset, Black.	New	69.00	\N	Active
179	20	1	Tecware Q3 Wireless Gaming Headset	HS-TW-Q3-NEW	Tecware Q3 Wireless Gaming Headset.	New	153.00	\N	Active
180	20	2	HyperX Cloud Stinger 2 Gaming Headset White	HS-HX-STNGR2-WHT-NEW	HyperX Cloud Stinger 2 Gaming Headset, White edition.	New	209.00	\N	Active
181	21	1	Vinnfier Icon 100 Speaker	SPK-VNF-ICON100-NEW	Vinnfier Icon 100 compact desktop speaker.	New	35.00	\N	Active
182	22	1	Marvo Gaming GT-019 Pact 40 Gaming Controller	CTRL-MARVO-GT019-NEW	Marvo Gaming GT-019 Pact 40 wired gaming controller.	New	69.00	\N	Active
183	22	1	Marvo Gaming GT-80 Pact 60 Wireless Gaming Controller	CTRL-MARVO-GT80-NEW	Marvo Gaming GT-80 Pact 60 wireless gaming controller.	New	99.00	\N	Active
184	23	1	WiFi 6 & Bluetooth Adapter	ACC-WIFI6-BT-NEW	WiFi 6 & Bluetooth PCIe adapter card.	New	39.00	\N	Active
185	23	1	Orico 2.5" Hard Drive Enclosure	ACC-ORC-HDD-ENC-NEW	Orico 2.5" USB3.0 Hard Drive Enclosure. For SATA SSD/HDD.	New	29.00	\N	Active
186	23	1	Mercusys AC1200 WiFi/Bluetooth PCIe Adapter	ACC-MRC-AC1200-NEW	Mercusys AC1200 Dual-Band WiFi & Bluetooth 4.2 PCIe Adapter.	New	89.00	\N	Active
187	23	1	Cooler Master Thermal Compound Kit	ACC-CM-THERM-KIT-NEW	Cooler Master Thermal Compound kit for CPU/GPU.	New	15.00	\N	Active
188	23	2	AOC AM102H2 Desk Mount Monitor Arm	ACC-AOC-AM102H2-NEW	AOC AM102H2 Single Monitor Desk Mount Arm, Black & Orange.	New	135.00	\N	Active
189	23	1	Thermalright TF-7 Thermal Paste	ACC-TRL-TF7-NEW	Thermalright TF-7 high performance thermal paste.	New	15.00	\N	Active
190	23	1	AsiaHorse Extension Cable 4-Kit	ACC-ASH-EXT-4KIT-NEW	AsiaHorse Extension Cable 4-Kit: Mobo 24pin x1, PCIE 6+2pin x2, CPU 4+4pin x1. Sleeve cables.	New	85.00	\N	Active
191	23	1	Flexible ARGB Board Mobo 24pin	ACC-ARGB-BOARD-24P-NEW	Flexible ARGB LED Board for Motherboard 24-pin connector. Aesthetic cable mod.	New	89.00	\N	Active
192	23	1	Flexible ARGB Board GPU	ACC-ARGB-BOARD-GPU-NEW	Flexible ARGB LED Board for GPU power connector. Aesthetic cable mod.	New	89.00	\N	Active
193	23	1	Slev.30 Extension Cable 4-Kit	ACC-SLV-EXT-4KIT-NEW	Slev.30 Extension Cable 4-Kit: Mobo 24pin x1, PCIE 6+2pin x2, CPU 4+4pin x1. Budget sleeve cables.	New	69.00	\N	Active
194	23	1	HDMI Cable	ACC-CABLE-HDMI-NEW	Standard HDMI cable.	New	29.00	\N	Active
195	23	1	Power Cord	ACC-CABLE-POWE-NEW	Standard PC power cord (IEC C13 to 3-pin plug).	New	25.00	\N	Active
196	23	1	DP to HDMI Converter	ACC-CONV-DP-HDMI-NEW	DisplayPort to HDMI converter/adapter.	New	25.00	\N	Active
197	23	1	DisplayPort Cable	ACC-CABLE-DP-NEW	Standard DisplayPort cable.	New	29.00	\N	Active
\.


--
-- Data for Name: stock_movements; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.stock_movements (movement_id, product_id, movement_type, quantity, movement_date, remarks) FROM stdin;
1	1	IN	14	2026-11-12 01:04:01.452469	Opening stock seeded from BP Tech inventory record
2	2	IN	8	2026-11-12 01:04:01.463976	Opening stock seeded from BP Tech inventory record
3	3	IN	3	2026-11-12 01:04:01.470942	Opening stock seeded from BP Tech inventory record
4	4	IN	6	2026-11-12 01:04:01.477229	Opening stock seeded from BP Tech inventory record
5	5	IN	10	2026-11-12 01:04:01.484317	Opening stock seeded from BP Tech inventory record
6	6	IN	25	2026-11-12 01:04:01.490535	Opening stock seeded from BP Tech inventory record
7	7	IN	2	2026-11-12 01:04:01.496779	Opening stock seeded from BP Tech inventory record
8	8	IN	18	2026-11-12 01:04:01.503403	Opening stock seeded from BP Tech inventory record
9	9	IN	12	2026-11-12 01:04:01.508979	Opening stock seeded from BP Tech inventory record
10	10	IN	30	2026-11-12 01:04:01.514824	Opening stock seeded from BP Tech inventory record
11	11	IN	1	2026-11-12 01:04:01.517205	Opening stock seeded from BP Tech inventory record
12	12	IN	2	2026-11-12 01:16:14.125924	Opening stock — seeded from BP Tech pricelist 10/11/2026
13	13	IN	2	2026-11-12 01:16:14.135321	Opening stock — seeded from BP Tech pricelist 10/11/2026
14	14	IN	2	2026-11-12 01:16:14.142623	Opening stock — seeded from BP Tech pricelist 10/11/2026
15	15	IN	2	2026-11-12 01:16:14.14906	Opening stock — seeded from BP Tech pricelist 10/11/2026
16	16	IN	1	2026-11-12 01:16:14.156946	Opening stock — seeded from BP Tech pricelist 10/11/2026
17	17	IN	1	2026-11-12 01:16:14.163598	Opening stock — seeded from BP Tech pricelist 10/11/2026
18	18	IN	1	2026-11-12 01:16:14.169922	Opening stock — seeded from BP Tech pricelist 10/11/2026
19	19	IN	1	2026-11-12 01:16:14.175165	Opening stock — seeded from BP Tech pricelist 10/11/2026
20	20	IN	1	2026-11-12 01:16:14.180526	Opening stock — seeded from BP Tech pricelist 10/11/2026
21	21	IN	1	2026-11-12 01:16:14.186621	Opening stock — seeded from BP Tech pricelist 10/11/2026
22	22	IN	5	2026-11-12 01:16:14.19184	Opening stock — seeded from BP Tech pricelist 10/11/2026
23	23	IN	4	2026-11-12 01:16:14.197	Opening stock — seeded from BP Tech pricelist 10/11/2026
24	24	IN	4	2026-11-12 01:16:14.202469	Opening stock — seeded from BP Tech pricelist 10/11/2026
25	25	IN	3	2026-11-12 01:16:14.207378	Opening stock — seeded from BP Tech pricelist 10/11/2026
26	26	IN	3	2026-11-12 01:16:14.212474	Opening stock — seeded from BP Tech pricelist 10/11/2026
27	27	IN	10	2026-11-12 01:16:14.219539	Opening stock — seeded from BP Tech pricelist 10/11/2026
28	28	IN	8	2026-11-12 01:16:14.224409	Opening stock — seeded from BP Tech pricelist 10/11/2026
29	29	IN	6	2026-11-12 01:16:14.229232	Opening stock — seeded from BP Tech pricelist 10/11/2026
30	30	IN	4	2026-11-12 01:16:14.234309	Opening stock — seeded from BP Tech pricelist 10/11/2026
31	31	IN	8	2026-11-12 01:16:14.239058	Opening stock — seeded from BP Tech pricelist 10/11/2026
32	32	IN	6	2026-11-12 01:16:14.243882	Opening stock — seeded from BP Tech pricelist 10/11/2026
33	33	IN	5	2026-11-12 01:16:14.249218	Opening stock — seeded from BP Tech pricelist 10/11/2026
34	34	IN	4	2026-11-12 01:16:14.254111	Opening stock — seeded from BP Tech pricelist 10/11/2026
35	35	IN	3	2026-11-12 01:16:14.259117	Opening stock — seeded from BP Tech pricelist 10/11/2026
36	36	IN	6	2026-11-12 01:16:14.265841	Opening stock — seeded from BP Tech pricelist 10/11/2026
37	37	IN	8	2026-11-12 01:16:14.270833	Opening stock — seeded from BP Tech pricelist 10/11/2026
38	38	IN	6	2026-11-12 01:16:14.275729	Opening stock — seeded from BP Tech pricelist 10/11/2026
39	39	IN	2	2026-11-12 01:16:14.281649	Opening stock — seeded from BP Tech pricelist 10/11/2026
40	40	IN	8	2026-11-12 01:16:14.28667	Opening stock — seeded from BP Tech pricelist 10/11/2026
41	41	IN	8	2026-11-12 01:16:14.291598	Opening stock — seeded from BP Tech pricelist 10/11/2026
42	42	IN	6	2026-11-12 01:16:14.297017	Opening stock — seeded from BP Tech pricelist 10/11/2026
43	43	IN	6	2026-11-12 01:16:14.302024	Opening stock — seeded from BP Tech pricelist 10/11/2026
44	44	IN	3	2026-11-12 01:16:14.307041	Opening stock — seeded from BP Tech pricelist 10/11/2026
45	45	IN	8	2026-11-12 01:16:14.312283	Opening stock — seeded from BP Tech pricelist 10/11/2026
46	46	IN	5	2026-11-12 01:16:14.317258	Opening stock — seeded from BP Tech pricelist 10/11/2026
47	47	IN	5	2026-11-12 01:16:14.322285	Opening stock — seeded from BP Tech pricelist 10/11/2026
48	48	IN	6	2026-11-12 01:16:14.328	Opening stock — seeded from BP Tech pricelist 10/11/2026
49	49	IN	5	2026-11-12 01:16:14.332862	Opening stock — seeded from BP Tech pricelist 10/11/2026
50	50	IN	4	2026-11-12 01:16:14.337792	Opening stock — seeded from BP Tech pricelist 10/11/2026
51	51	IN	5	2026-11-12 01:16:14.342851	Opening stock — seeded from BP Tech pricelist 10/11/2026
52	52	IN	4	2026-11-12 01:16:14.347692	Opening stock — seeded from BP Tech pricelist 10/11/2026
53	53	IN	5	2026-11-12 01:16:14.352667	Opening stock — seeded from BP Tech pricelist 10/11/2026
54	54	IN	4	2026-11-12 01:16:14.357832	Opening stock — seeded from BP Tech pricelist 10/11/2026
55	55	IN	3	2026-11-12 01:16:14.362551	Opening stock — seeded from BP Tech pricelist 10/11/2026
56	56	IN	4	2026-11-12 01:16:14.367369	Opening stock — seeded from BP Tech pricelist 10/11/2026
57	57	IN	3	2026-11-12 01:16:14.372317	Opening stock — seeded from BP Tech pricelist 10/11/2026
58	58	IN	3	2026-11-12 01:16:14.377266	Opening stock — seeded from BP Tech pricelist 10/11/2026
59	59	IN	3	2026-11-12 01:16:14.382249	Opening stock — seeded from BP Tech pricelist 10/11/2026
60	60	IN	3	2026-11-12 01:16:14.387409	Opening stock — seeded from BP Tech pricelist 10/11/2026
61	61	IN	6	2026-11-12 01:16:14.392656	Opening stock — seeded from BP Tech pricelist 10/11/2026
62	62	IN	3	2026-11-12 01:16:14.397598	Opening stock — seeded from BP Tech pricelist 10/11/2026
63	63	IN	3	2026-11-12 01:16:14.402521	Opening stock — seeded from BP Tech pricelist 10/11/2026
64	64	IN	3	2026-11-12 01:16:14.407468	Opening stock — seeded from BP Tech pricelist 10/11/2026
65	65	IN	4	2026-11-12 01:16:14.412186	Opening stock — seeded from BP Tech pricelist 10/11/2026
66	66	IN	3	2026-11-12 01:16:14.4171	Opening stock — seeded from BP Tech pricelist 10/11/2026
67	67	IN	15	2026-11-12 01:16:14.422183	Opening stock — seeded from BP Tech pricelist 10/11/2026
68	68	IN	12	2026-11-12 01:16:14.426972	Opening stock — seeded from BP Tech pricelist 10/11/2026
69	69	IN	10	2026-11-12 01:16:14.431802	Opening stock — seeded from BP Tech pricelist 10/11/2026
70	70	IN	10	2026-11-12 01:16:14.437881	Opening stock — seeded from BP Tech pricelist 10/11/2026
71	71	IN	8	2026-11-12 01:16:14.443525	Opening stock — seeded from BP Tech pricelist 10/11/2026
72	72	IN	12	2026-11-12 01:16:14.449146	Opening stock — seeded from BP Tech pricelist 10/11/2026
73	73	IN	10	2026-11-12 01:16:14.456413	Opening stock — seeded from BP Tech pricelist 10/11/2026
74	74	IN	10	2026-11-12 01:16:14.461748	Opening stock — seeded from BP Tech pricelist 10/11/2026
75	75	IN	8	2026-11-12 01:16:14.466883	Opening stock — seeded from BP Tech pricelist 10/11/2026
76	76	IN	10	2026-11-12 01:16:14.471948	Opening stock — seeded from BP Tech pricelist 10/11/2026
77	77	IN	12	2026-11-12 01:16:14.476743	Opening stock — seeded from BP Tech pricelist 10/11/2026
78	78	IN	10	2026-11-12 01:16:14.48242	Opening stock — seeded from BP Tech pricelist 10/11/2026
79	79	IN	12	2026-11-12 01:16:14.487431	Opening stock — seeded from BP Tech pricelist 10/11/2026
80	80	IN	8	2026-11-12 01:16:14.492532	Opening stock — seeded from BP Tech pricelist 10/11/2026
81	81	IN	6	2026-11-12 01:16:14.498826	Opening stock — seeded from BP Tech pricelist 10/11/2026
82	82	IN	8	2026-11-12 01:16:14.505061	Opening stock — seeded from BP Tech pricelist 10/11/2026
83	83	IN	8	2026-11-12 01:16:14.511175	Opening stock — seeded from BP Tech pricelist 10/11/2026
84	84	IN	6	2026-11-12 01:16:14.516693	Opening stock — seeded from BP Tech pricelist 10/11/2026
85	85	IN	3	2026-11-12 01:16:14.522069	Opening stock — seeded from BP Tech pricelist 10/11/2026
86	86	IN	5	2026-11-12 01:16:14.527649	Opening stock — seeded from BP Tech pricelist 10/11/2026
87	87	IN	4	2026-11-12 01:16:14.532871	Opening stock — seeded from BP Tech pricelist 10/11/2026
88	88	IN	3	2026-11-12 01:16:14.537766	Opening stock — seeded from BP Tech pricelist 10/11/2026
89	89	IN	8	2026-11-12 01:16:14.543073	Opening stock — seeded from BP Tech pricelist 10/11/2026
90	90	IN	6	2026-11-12 01:16:14.548185	Opening stock — seeded from BP Tech pricelist 10/11/2026
91	91	IN	4	2026-11-12 01:16:14.553233	Opening stock — seeded from BP Tech pricelist 10/11/2026
92	92	IN	6	2026-11-12 01:16:14.558311	Opening stock — seeded from BP Tech pricelist 10/11/2026
93	93	IN	8	2026-11-12 01:16:14.563248	Opening stock — seeded from BP Tech pricelist 10/11/2026
94	94	IN	8	2026-11-12 01:16:14.568037	Opening stock — seeded from BP Tech pricelist 10/11/2026
95	95	IN	8	2026-11-12 01:16:14.573521	Opening stock — seeded from BP Tech pricelist 10/11/2026
96	96	IN	6	2026-11-12 01:16:14.578596	Opening stock — seeded from BP Tech pricelist 10/11/2026
97	97	IN	8	2026-11-12 01:16:14.583694	Opening stock — seeded from BP Tech pricelist 10/11/2026
98	98	IN	10	2026-11-12 01:16:14.589035	Opening stock — seeded from BP Tech pricelist 10/11/2026
99	99	IN	10	2026-11-12 01:16:14.593982	Opening stock — seeded from BP Tech pricelist 10/11/2026
100	100	IN	4	2026-11-12 01:16:14.598916	Opening stock — seeded from BP Tech pricelist 10/11/2026
101	101	IN	8	2026-11-12 01:16:14.603998	Opening stock — seeded from BP Tech pricelist 10/11/2026
102	102	IN	6	2026-11-12 01:16:14.608918	Opening stock — seeded from BP Tech pricelist 10/11/2026
103	103	IN	4	2026-11-12 01:16:14.613798	Opening stock — seeded from BP Tech pricelist 10/11/2026
104	104	IN	8	2026-11-12 01:16:14.619069	Opening stock — seeded from BP Tech pricelist 10/11/2026
105	105	IN	8	2026-11-12 01:16:14.624289	Opening stock — seeded from BP Tech pricelist 10/11/2026
106	106	IN	6	2026-11-12 01:16:14.629987	Opening stock — seeded from BP Tech pricelist 10/11/2026
107	107	IN	4	2026-11-12 01:16:14.635608	Opening stock — seeded from BP Tech pricelist 10/11/2026
108	108	IN	4	2026-11-12 01:16:14.640538	Opening stock — seeded from BP Tech pricelist 10/11/2026
109	109	IN	3	2026-11-12 01:16:14.645453	Opening stock — seeded from BP Tech pricelist 10/11/2026
110	110	IN	8	2026-11-12 01:16:14.650561	Opening stock — seeded from BP Tech pricelist 10/11/2026
111	111	IN	8	2026-11-12 01:16:14.655423	Opening stock — seeded from BP Tech pricelist 10/11/2026
112	112	IN	6	2026-11-12 01:16:14.660275	Opening stock — seeded from BP Tech pricelist 10/11/2026
113	113	IN	6	2026-11-12 01:16:14.665595	Opening stock — seeded from BP Tech pricelist 10/11/2026
114	114	IN	5	2026-11-12 01:16:14.670922	Opening stock — seeded from BP Tech pricelist 10/11/2026
115	115	IN	5	2026-11-12 01:16:14.676716	Opening stock — seeded from BP Tech pricelist 10/11/2026
116	116	IN	5	2026-11-12 01:16:14.682659	Opening stock — seeded from BP Tech pricelist 10/11/2026
117	117	IN	4	2026-11-12 01:16:14.687654	Opening stock — seeded from BP Tech pricelist 10/11/2026
118	118	IN	4	2026-11-12 01:16:14.692385	Opening stock — seeded from BP Tech pricelist 10/11/2026
119	119	IN	4	2026-11-12 01:16:14.697314	Opening stock — seeded from BP Tech pricelist 10/11/2026
120	120	IN	4	2026-11-12 01:16:14.702085	Opening stock — seeded from BP Tech pricelist 10/11/2026
121	121	IN	8	2026-11-12 01:16:14.706753	Opening stock — seeded from BP Tech pricelist 10/11/2026
122	122	IN	5	2026-11-12 01:16:14.711603	Opening stock — seeded from BP Tech pricelist 10/11/2026
123	123	IN	4	2026-11-12 01:16:14.716657	Opening stock — seeded from BP Tech pricelist 10/11/2026
124	124	IN	10	2026-11-12 01:16:14.721423	Opening stock — seeded from BP Tech pricelist 10/11/2026
125	125	IN	8	2026-11-12 01:16:14.726265	Opening stock — seeded from BP Tech pricelist 10/11/2026
126	126	IN	6	2026-11-12 01:16:14.731591	Opening stock — seeded from BP Tech pricelist 10/11/2026
127	127	IN	4	2026-11-12 01:16:14.73631	Opening stock — seeded from BP Tech pricelist 10/11/2026
128	128	IN	12	2026-11-12 01:16:14.741145	Opening stock — seeded from BP Tech pricelist 10/11/2026
129	129	IN	10	2026-11-12 01:16:14.746096	Opening stock — seeded from BP Tech pricelist 10/11/2026
130	130	IN	8	2026-11-12 01:16:14.750895	Opening stock — seeded from BP Tech pricelist 10/11/2026
131	131	IN	6	2026-11-12 01:16:14.755649	Opening stock — seeded from BP Tech pricelist 10/11/2026
132	132	IN	6	2026-11-12 01:16:14.760668	Opening stock — seeded from BP Tech pricelist 10/11/2026
133	133	IN	5	2026-11-12 01:16:14.765376	Opening stock — seeded from BP Tech pricelist 10/11/2026
134	134	IN	5	2026-11-12 01:16:14.770157	Opening stock — seeded from BP Tech pricelist 10/11/2026
135	135	IN	4	2026-11-12 01:16:14.775278	Opening stock — seeded from BP Tech pricelist 10/11/2026
136	136	IN	3	2026-11-12 01:16:14.780148	Opening stock — seeded from BP Tech pricelist 10/11/2026
137	137	IN	4	2026-11-12 01:16:14.785162	Opening stock — seeded from BP Tech pricelist 10/11/2026
138	138	IN	3	2026-11-12 01:16:14.790484	Opening stock — seeded from BP Tech pricelist 10/11/2026
139	139	IN	4	2026-11-12 01:16:14.79535	Opening stock — seeded from BP Tech pricelist 10/11/2026
140	140	IN	5	2026-11-12 01:16:14.800108	Opening stock — seeded from BP Tech pricelist 10/11/2026
141	141	IN	6	2026-11-12 01:16:14.805174	Opening stock — seeded from BP Tech pricelist 10/11/2026
142	142	IN	8	2026-11-12 01:16:14.809946	Opening stock — seeded from BP Tech pricelist 10/11/2026
143	143	IN	15	2026-11-12 01:16:14.815155	Opening stock — seeded from BP Tech pricelist 10/11/2026
144	144	IN	15	2026-11-12 01:16:14.819905	Opening stock — seeded from BP Tech pricelist 10/11/2026
145	145	IN	12	2026-11-12 01:16:14.824967	Opening stock — seeded from BP Tech pricelist 10/11/2026
146	146	IN	10	2026-11-12 01:16:14.829983	Opening stock — seeded from BP Tech pricelist 10/11/2026
147	147	IN	10	2026-11-12 01:16:14.834829	Opening stock — seeded from BP Tech pricelist 10/11/2026
148	148	IN	10	2026-11-12 01:16:14.839765	Opening stock — seeded from BP Tech pricelist 10/11/2026
149	149	IN	50	2026-11-12 01:16:14.844555	Opening stock — seeded from BP Tech pricelist 10/11/2026
150	150	IN	30	2026-11-12 01:16:14.849271	Opening stock — seeded from BP Tech pricelist 10/11/2026
151	151	IN	10	2026-11-12 01:16:14.854498	Opening stock — seeded from BP Tech pricelist 10/11/2026
152	152	IN	8	2026-11-12 01:16:14.85924	Opening stock — seeded from BP Tech pricelist 10/11/2026
153	153	IN	10	2026-11-12 01:16:14.864189	Opening stock — seeded from BP Tech pricelist 10/11/2026
154	154	IN	6	2026-11-12 01:16:14.869242	Opening stock — seeded from BP Tech pricelist 10/11/2026
155	155	IN	5	2026-11-12 01:16:14.874104	Opening stock — seeded from BP Tech pricelist 10/11/2026
156	156	IN	5	2026-11-12 01:16:14.878932	Opening stock — seeded from BP Tech pricelist 10/11/2026
157	157	IN	5	2026-11-12 01:16:14.884606	Opening stock — seeded from BP Tech pricelist 10/11/2026
158	158	IN	5	2026-11-12 01:16:14.891397	Opening stock — seeded from BP Tech pricelist 10/11/2026
159	159	IN	4	2026-11-12 01:16:14.896467	Opening stock — seeded from BP Tech pricelist 10/11/2026
160	160	IN	4	2026-11-12 01:16:14.901687	Opening stock — seeded from BP Tech pricelist 10/11/2026
161	161	IN	4	2026-11-12 01:16:14.906771	Opening stock — seeded from BP Tech pricelist 10/11/2026
162	162	IN	15	2026-11-12 01:16:14.911575	Opening stock — seeded from BP Tech pricelist 10/11/2026
163	163	IN	12	2026-11-12 01:16:14.917981	Opening stock — seeded from BP Tech pricelist 10/11/2026
164	164	IN	10	2026-11-12 01:16:14.922991	Opening stock — seeded from BP Tech pricelist 10/11/2026
165	165	IN	10	2026-11-12 01:16:14.927874	Opening stock — seeded from BP Tech pricelist 10/11/2026
166	166	IN	8	2026-11-12 01:16:14.934124	Opening stock — seeded from BP Tech pricelist 10/11/2026
167	167	IN	6	2026-11-12 01:16:14.940074	Opening stock — seeded from BP Tech pricelist 10/11/2026
168	168	IN	8	2026-11-12 01:16:14.945846	Opening stock — seeded from BP Tech pricelist 10/11/2026
169	169	IN	6	2026-11-12 01:16:14.95063	Opening stock — seeded from BP Tech pricelist 10/11/2026
170	170	IN	6	2026-11-12 01:16:14.956245	Opening stock — seeded from BP Tech pricelist 10/11/2026
171	171	IN	10	2026-11-12 01:16:14.965189	Opening stock — seeded from BP Tech pricelist 10/11/2026
172	172	IN	10	2026-11-12 01:16:14.970544	Opening stock — seeded from BP Tech pricelist 10/11/2026
173	173	IN	6	2026-11-12 01:16:14.975597	Opening stock — seeded from BP Tech pricelist 10/11/2026
174	174	IN	6	2026-11-12 01:16:14.980889	Opening stock — seeded from BP Tech pricelist 10/11/2026
175	175	IN	5	2026-11-12 01:16:14.985828	Opening stock — seeded from BP Tech pricelist 10/11/2026
176	176	IN	10	2026-11-12 01:16:14.991088	Opening stock — seeded from BP Tech pricelist 10/11/2026
177	177	IN	10	2026-11-12 01:16:14.99619	Opening stock — seeded from BP Tech pricelist 10/11/2026
178	178	IN	8	2026-11-12 01:16:15.001272	Opening stock — seeded from BP Tech pricelist 10/11/2026
179	179	IN	5	2026-11-12 01:16:15.006117	Opening stock — seeded from BP Tech pricelist 10/11/2026
180	180	IN	4	2026-11-12 01:16:15.011501	Opening stock — seeded from BP Tech pricelist 10/11/2026
181	181	IN	10	2026-11-12 01:16:15.016234	Opening stock — seeded from BP Tech pricelist 10/11/2026
182	182	IN	8	2026-11-12 01:16:15.021646	Opening stock — seeded from BP Tech pricelist 10/11/2026
183	183	IN	6	2026-11-12 01:16:15.028377	Opening stock — seeded from BP Tech pricelist 10/11/2026
184	184	IN	15	2026-11-12 01:16:15.033222	Opening stock — seeded from BP Tech pricelist 10/11/2026
185	185	IN	15	2026-11-12 01:16:15.038125	Opening stock — seeded from BP Tech pricelist 10/11/2026
186	186	IN	10	2026-11-12 01:16:15.043503	Opening stock — seeded from BP Tech pricelist 10/11/2026
187	187	IN	30	2026-11-12 01:16:15.048258	Opening stock — seeded from BP Tech pricelist 10/11/2026
188	188	IN	5	2026-11-12 01:16:15.053057	Opening stock — seeded from BP Tech pricelist 10/11/2026
189	189	IN	30	2026-11-12 01:16:15.058736	Opening stock — seeded from BP Tech pricelist 10/11/2026
190	190	IN	10	2026-11-12 01:16:15.063607	Opening stock — seeded from BP Tech pricelist 10/11/2026
191	191	IN	8	2026-11-12 01:16:15.068476	Opening stock — seeded from BP Tech pricelist 10/11/2026
192	192	IN	8	2026-11-12 01:16:15.073434	Opening stock — seeded from BP Tech pricelist 10/11/2026
193	193	IN	10	2026-11-12 01:16:15.078165	Opening stock — seeded from BP Tech pricelist 10/11/2026
194	194	IN	25	2026-11-12 01:16:15.083045	Opening stock — seeded from BP Tech pricelist 10/11/2026
195	195	IN	20	2026-11-12 01:16:15.088221	Opening stock — seeded from BP Tech pricelist 10/11/2026
196	196	IN	15	2026-11-12 01:16:15.093115	Opening stock — seeded from BP Tech pricelist 10/11/2026
197	197	IN	15	2026-11-12 01:16:15.09534	Opening stock — seeded from BP Tech pricelist 10/11/2026
198	197	OUT	1	2026-11-12 14:47:47.668622	Sold earlier
199	197	IN	3	2026-12-04 10:14:45.210245	new stocks
200	197	IN	1	2026-12-04 10:24:59.973683	\N
201	196	OUT	1	2026-12-05 13:56:16.863703	Stripe Checkout cs_test_a0hDM0npiCVh2Lu43UBSLbp0ykhRWHnBHc798MOYNQpah7U2gBVf7mieWb
202	195	OUT	1	2026-12-05 14:28:46.671518	Stripe Checkout cs_test_a0cyNoY48Eu29rQBMlSXPrHhKz6DFcwK7OxddSx1ADoLrv986Ct1d3dEDd
203	195	OUT	1	2026-12-06 15:00:54.486994	Stripe Checkout cs_test_b0LkE1AA239ToKxU9ERtUyhHDXKQY89RyZOa358yYHkfMlk2TPtpVE1BB9
204	196	OUT	1	2026-12-06 15:00:54.486999	Stripe Checkout cs_test_b0LkE1AA239ToKxU9ERtUyhHDXKQY89RyZOa358yYHkfMlk2TPtpVE1BB9
205	196	OUT	1	2026-12-08 10:24:13.766731	Stripe Checkout cs_test_a0Dc5L60DgD7vipttt05CGitrlIengmxnU9d265yDL3IVvUi5IRIwvAjMN
\.


--
-- Data for Name: suppliers; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.suppliers (supplier_id, supplier_name, contact_number, email, address) FROM stdin;
1	Ban Leong Technologies	+603-7956-6300	sales@banleong.com.my	Petaling Jaya, Selangor, Malaysia
2	Ingram Micro Malaysia	+603-7952-8188	orders@ingrammicro.com.my	Kuala Lumpur, Malaysia
3	Tech Data Malaysia	+603-7880-9999	info@techdata.com.my	Subang Jaya, Selangor, Malaysia
4	BP Tech Trade-In & Direct Sourcing	+601-2345-6789	tradein@bptech.com.my	Batu Pahat, Johor, Malaysia
\.


--
-- Name: admins_admin_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.admins_admin_id_seq', 1, true);


--
-- Name: categories_category_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.categories_category_id_seq', 23, true);


--
-- Name: inventory_inventory_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.inventory_inventory_id_seq', 197, true);


--
-- Name: products_product_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.products_product_id_seq', 197, true);


--
-- Name: stock_movements_movement_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.stock_movements_movement_id_seq', 205, true);


--
-- Name: suppliers_supplier_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.suppliers_supplier_id_seq', 4, true);


--
-- Name: admins admins_email_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.admins
    ADD CONSTRAINT admins_email_key UNIQUE (email);


--
-- Name: admins admins_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.admins
    ADD CONSTRAINT admins_pkey PRIMARY KEY (admin_id);


--
-- Name: categories categories_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.categories
    ADD CONSTRAINT categories_pkey PRIMARY KEY (category_id);


--
-- Name: inventory inventory_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.inventory
    ADD CONSTRAINT inventory_pkey PRIMARY KEY (inventory_id);


--
-- Name: inventory inventory_product_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.inventory
    ADD CONSTRAINT inventory_product_id_key UNIQUE (product_id);


--
-- Name: products products_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_pkey PRIMARY KEY (product_id);


--
-- Name: stock_movements stock_movements_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.stock_movements
    ADD CONSTRAINT stock_movements_pkey PRIMARY KEY (movement_id);


--
-- Name: suppliers suppliers_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.suppliers
    ADD CONSTRAINT suppliers_pkey PRIMARY KEY (supplier_id);


--
-- Name: ix_admins_admin_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_admins_admin_id ON public.admins USING btree (admin_id);


--
-- Name: ix_admins_username; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX ix_admins_username ON public.admins USING btree (username);


--
-- Name: ix_categories_category_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_categories_category_id ON public.categories USING btree (category_id);


--
-- Name: ix_categories_category_name; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX ix_categories_category_name ON public.categories USING btree (category_name);


--
-- Name: ix_inventory_inventory_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_inventory_inventory_id ON public.inventory USING btree (inventory_id);


--
-- Name: ix_products_product_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_products_product_id ON public.products USING btree (product_id);


--
-- Name: ix_products_product_name; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_products_product_name ON public.products USING btree (product_name);


--
-- Name: ix_products_sku; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX ix_products_sku ON public.products USING btree (sku);


--
-- Name: ix_stock_movements_movement_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_stock_movements_movement_id ON public.stock_movements USING btree (movement_id);


--
-- Name: ix_suppliers_supplier_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_suppliers_supplier_id ON public.suppliers USING btree (supplier_id);


--
-- Name: ix_suppliers_supplier_name; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_suppliers_supplier_name ON public.suppliers USING btree (supplier_name);


--
-- Name: inventory inventory_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.inventory
    ADD CONSTRAINT inventory_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.products(product_id) ON DELETE CASCADE;


--
-- Name: products products_category_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_category_id_fkey FOREIGN KEY (category_id) REFERENCES public.categories(category_id) ON DELETE RESTRICT;


--
-- Name: products products_supplier_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_supplier_id_fkey FOREIGN KEY (supplier_id) REFERENCES public.suppliers(supplier_id) ON DELETE SET NULL;


--
-- Name: stock_movements stock_movements_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.stock_movements
    ADD CONSTRAINT stock_movements_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.products(product_id) ON DELETE CASCADE;


--
-- PostgreSQL database dump complete
--

\unrestrict hTUdteGPfy7PFCzPPe7WVQM8woGm5QloSo4VYRT4N0qW5bqk27ujCKqekuJ9RQp

