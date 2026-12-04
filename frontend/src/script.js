const API_BASE = "/api";

const form = document.getElementById("incident-form");
const tableBody = document.getElementById("incident-table-body");
const refreshButton = document.getElementById("refresh-button");
const searchInput = document.getElementById("search-input");
const statusFilter = document.getElementById("status-filter");
const priorityFilter = document.getElementById("priority-filter");
const submitButton = document.getElementById("submit-button");

const dialog = document.getElementById("incident-dialog");
const detailsContainer = document.getElementById("incident-details");
const statusForm = document.getElementById("status-form");

let incidents = [];
let selectedIncidentId = null;

function showMessage(elementId, message, type = "") {
    const element = document.getElementById(elementId);
    element.textContent = message;
    element.className = `message ${type}`;
}

async function apiRequest(path, options = {}) {
    const response = await fetch(`${API_BASE}${path}`, {
        ...options,
        headers: {
            "Content-Type": "application/json",
            ...options.headers
        }
    });

    if (!response.ok) {
        let errorMessage = `Request failed (${response.status})`;

        try {
            const errorData = await response.json();
            errorMessage = errorData.detail || errorData.message || errorMessage;
        } catch {
            // Keep the HTTP error message if the response is not JSON.
        }

        throw new Error(errorMessage);
    }

    if (response.status === 204) {
        return null;
    }

    return response.json();
}

function setConnectionStatus(online) {
    const indicator = document.getElementById("connection-indicator");
    const text = document.getElementById("connection-text");

    indicator.className = `connection-indicator ${online ? "online" : "offline"}`;
    text.textContent = online ? "API connected" : "API unavailable";
}

async function checkApiHealth() {
    try {
        await apiRequest("/health");
        setConnectionStatus(true);
    } catch (error) {
        setConnectionStatus(false);
        console.error("API health check failed:", error.message);
    }
}

function updateDashboardCounts() {
    document.getElementById("total-count").textContent = incidents.length;

    document.getElementById("open-count").textContent =
        incidents.filter(item => item.status === "Open").length;

    document.getElementById("progress-count").textContent =
        incidents.filter(item => item.status === "In Progress").length;

    document.getElementById("resolved-count").textContent =
        incidents.filter(item => item.status === "Resolved").length;
}

function makeBadge(value, type) {
    const badge = document.createElement("span");
    const safeValue = String(value || "Unknown").toLowerCase().replaceAll(" ", "-");

    badge.className = `${type} ${type}-${safeValue}`;
    badge.textContent = value || "Unknown";

    return badge;
}

function formatDate(value) {
    if (!value) return "—";

    const date = new Date(value);

    if (Number.isNaN(date.getTime())) return "—";

    return date.toLocaleString();
}

function createCell(content) {
    const cell = document.createElement("td");

    if (content instanceof Node) {
        cell.appendChild(content);
    } else {
        cell.textContent = content ?? "—";
    }

    return cell;
}

function renderIncidents() {
    const searchTerm = searchInput.value.trim().toLowerCase();
    const selectedStatus = statusFilter.value;
    const selectedPriority = priorityFilter.value;

    const filtered = incidents.filter(item => {
        const searchableText = [
            item.id,
            item.title,
            item.category,
            item.description
        ].join(" ").toLowerCase();

        return (
            searchableText.includes(searchTerm) &&
            (!selectedStatus || item.status === selectedStatus) &&
            (!selectedPriority || item.priority === selectedPriority)
        );
    });

    tableBody.replaceChildren();

    document.getElementById("incident-total-label").textContent =
        `${filtered.length} of ${incidents.length} incidents`;

    if (filtered.length === 0) {
        const row = document.createElement("tr");
        const cell = document.createElement("td");

        cell.colSpan = 6;
        cell.className = "empty-state";
        cell.textContent = incidents.length === 0
            ? "No incidents found. Create the first incident."
            : "No incidents match your filters.";

        row.appendChild(cell);
        tableBody.appendChild(row);
        return;
    }

    filtered.forEach(item => {
        const row = document.createElement("tr");

        const titleCell = document.createElement("td");
        const title = document.createElement("div");
        title.className = "incident-title";
        title.textContent = item.title;
        titleCell.appendChild(title);

        row.appendChild(titleCell);
        row.appendChild(createCell(item.category));
        row.appendChild(createCell(makeBadge(item.priority, "priority")));
        row.appendChild(createCell(makeBadge(item.status, "status")));
        row.appendChild(createCell(formatDate(item.created_at)));

        const actionButton = document.createElement("button");
        actionButton.type = "button";
        actionButton.className = "view-button";
        actionButton.textContent = "View";
        actionButton.addEventListener("click", () => openIncident(item.id));

        row.appendChild(createCell(actionButton));
        tableBody.appendChild(row);
    });
}

async function loadIncidents() {
    tableBody.innerHTML =
        '<tr><td colspan="6" class="empty-state">Loading incidents...</td></tr>';

    try {
        const data = await apiRequest("/incidents");

        incidents = Array.isArray(data) ? data : data.items;

        if (!Array.isArray(incidents)) {
            throw new Error("Unexpected incident API response format.");
        }

        setConnectionStatus(true);
        updateDashboardCounts();
        renderIncidents();
        showMessage("table-message", "");
    } catch (error) {
        incidents = [];
        updateDashboardCounts();
        renderIncidents();
        setConnectionStatus(false);
        showMessage("table-message", error.message, "error");
    }
}

async function createIncident(event) {
    event.preventDefault();

    const formData = new FormData(form);

    const incident = {
        title: formData.get("title").trim(),
        category: formData.get("category"),
        priority: formData.get("priority"),
        description: formData.get("description").trim()
    };

    submitButton.disabled = true;
    submitButton.textContent = "Submitting...";
    showMessage("form-message", "");

    try {
        await apiRequest("/incidents", {
            method: "POST",
            body: JSON.stringify(incident)
        });

        form.reset();
        showMessage("form-message", "Incident created successfully.", "success");
        await loadIncidents();
    } catch (error) {
        showMessage("form-message", error.message, "error");
    } finally {
        submitButton.disabled = false;
        submitButton.textContent = "Submit Incident";
    }
}

function addDetail(label, value) {
    const wrapper = document.createElement("div");
    wrapper.className = "detail-row";

    const labelElement = document.createElement("span");
    labelElement.className = "detail-label";
    labelElement.textContent = label;

    const valueElement = document.createElement("span");
    valueElement.className = "detail-value";
    valueElement.textContent = value || "—";

    wrapper.append(labelElement, valueElement);
    detailsContainer.appendChild(wrapper);
}

async function openIncident(id) {
    try {
        const incident = await apiRequest(`/incidents/${encodeURIComponent(id)}`);

        selectedIncidentId = incident.id;
        detailsContainer.replaceChildren();

        addDetail("Incident ID", incident.id);
        addDetail("Title", incident.title);
        addDetail("Category", incident.category);
        addDetail("Priority", incident.priority);
        addDetail("Description", incident.description);
        addDetail("Status", incident.status);
        addDetail("Created", formatDate(incident.created_at));

        document.getElementById("detail-status").value = incident.status;
        showMessage("detail-message", "");
        dialog.showModal();
    } catch (error) {
        showMessage("table-message", error.message, "error");
    }
}

async function updateIncidentStatus(event) {
    event.preventDefault();

    if (selectedIncidentId === null) return;

    const newStatus = document.getElementById("detail-status").value;

    try {
        await apiRequest(`/incidents/${encodeURIComponent(selectedIncidentId)}`, {
            method: "PATCH",
            body: JSON.stringify({ status: newStatus })
        });

        showMessage("detail-message", "Status updated successfully.", "success");
        await loadIncidents();
        dialog.close();
    } catch (error) {
        showMessage("detail-message", error.message, "error");
    }
}

form.addEventListener("submit", createIncident);
statusForm.addEventListener("submit", updateIncidentStatus);
refreshButton.addEventListener("click", loadIncidents);
searchInput.addEventListener("input", renderIncidents);
statusFilter.addEventListener("change", renderIncidents);
priorityFilter.addEventListener("change", renderIncidents);

document.getElementById("close-dialog").addEventListener("click", () => {
    dialog.close();
});

checkApiHealth();
loadIncidents();

