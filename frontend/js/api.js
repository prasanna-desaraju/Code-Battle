// Change this to your actual backend URL (update when deploying)
// Local: "http://localhost:8080"
// Production: "http://your_droplet_ip:8080" or "https://your_domain"
const API_BASE = "http://206.189.135.128:8080";

// GET request
async function apiGet(path) {
  try {
    const res = await fetch(API_BASE + path, {
      method: "GET",
      headers: {
        "Content-Type": "application/json",
      },
    });

    if (!res.ok) {
      throw new Error(`HTTP error! status: ${res.status}`);
    }

    return await res.json();
  } catch (error) {
    console.error("API GET error:", error);
    throw error;
  }
}

// POST request
async function apiPost(path, body) {
  try {
    const res = await fetch(API_BASE + path, {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
      },
      body: JSON.stringify(body),
    });

    if (!res.ok) {
      throw new Error(`HTTP error! status: ${res.status}`);
    }

    return await res.json();
  } catch (error) {
    console.error("API POST error:", error);
    throw error;
  }
}

// PUT request
async function apiPut(path, body) {
  try {
    const res = await fetch(API_BASE + path, {
      method: "PUT",
      headers: {
        "Content-Type": "application/json",
      },
      body: JSON.stringify(body),
    });

    if (!res.ok) {
      throw new Error(`HTTP error! status: ${res.status}`);
    }

    return await res.json();
  } catch (error) {
    console.error("API PUT error:", error);
    throw error;
  }
}

// DELETE request
async function apiDelete(path) {
  try {
    const res = await fetch(API_BASE + path, {
      method: "DELETE",
      headers: {
        "Content-Type": "application/json",
      },
    });

    if (!res.ok) {
      throw new Error(`HTTP error! status: ${res.status}`);
    }

    return await res.json();
  } catch (error) {
    console.error("API DELETE error:", error);
    throw error;
  }
}
