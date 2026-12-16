const getApiBaseUrl = () => {
    const { protocol, hostname, port, origin } = window.location;

    // Opened by double-clicking the HTML file
    if (protocol === "file:") {
        return "http://127.0.0.1:8000/api";
    }

    const isLocal = hostname === "localhost" || hostname === "127.0.0.1";

    // Deployed (Render), or served directly by uvicorn on port 8000
    if (!isLocal || port === "8000") {
        return `${origin}/api`;
    }

    // Local frontend on another port (e.g. Live Server 5500) -> local backend
    return `http://${hostname}:8000/api`;
};