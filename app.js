const copies = [
  { copyId: 1, title: "Северный ветер", inventory: "INV-001", status: "available" },
  { copyId: 2, title: "Северный ветер", inventory: "INV-002", status: "rented" },
  { copyId: 3, title: "Город на воде", inventory: "INV-003", status: "available" },
  { copyId: 4, title: "Город на воде", inventory: "INV-004", status: "available" },
  { copyId: 5, title: "Звездный путь домой", inventory: "INV-005", status: "rented" },
  { copyId: 6, title: "Звездный путь домой", inventory: "INV-006", status: "available" },
  { copyId: 7, title: "Смех в полночь", inventory: "INV-007", status: "available" },
  { copyId: 8, title: "Смех в полночь", inventory: "INV-008", status: "maintenance" }
];

const bookings = [];
const events = [
  { time: "2024-11-01 00:00:00", type: "бронь создана", copyId: null },
  { time: "2024-11-09 00:00:00", type: "экземпляр возвращен", copyId: 1 },
  { time: "2024-11-11 00:00:00", type: "экземпляр возвращен", copyId: 2 }
];

let nextBookingId = 100;

const statusLabels = {
  available: "Доступен",
  rented: "На выдаче",
  maintenance: "На обслуживании"
};

function renderCopies(filterText = "") {
  const list = document.getElementById("filmsList");
  list.innerHTML = "";

  const query = filterText.trim().toLowerCase();
  const filtered = copies.filter(c =>
    c.title.toLowerCase().includes(query) ||
    c.inventory.toLowerCase().includes(query)
  );

  if (filtered.length === 0) {
    const li = document.createElement("li");
    li.textContent = "Экземпляры не найдены";
    list.appendChild(li);
    return;
  }

  filtered.forEach(c => {
    const li = document.createElement("li");
    li.innerHTML = `
      <span>${c.title} (ID ${c.copyId}, ${c.inventory})</span>
      <span class="status-${c.status}">${statusLabels[c.status]}</span>
    `;
    list.appendChild(li);
  });
}

function renderBookings() {
  const tbody = document.getElementById("bookingsTable");
  tbody.innerHTML = "";
  bookings.forEach(b => {
    const tr = document.createElement("tr");
    tr.innerHTML = `
      <td>${b.bookingId}</td>
      <td>${b.clientId}</td>
      <td>${b.copyIds.join(", ")}</td>
      <td>${b.createdAt}</td>
    `;
    tbody.appendChild(tr);
  });
}

function renderEvents() {
  const tbody = document.getElementById("eventsTable");
  tbody.innerHTML = "";
  events.forEach(e => {
    const tr = document.createElement("tr");
    tr.innerHTML = `
      <td>${e.time}</td>
      <td>${e.type}</td>
      <td>${e.copyId ?? "-"}</td>
    `;
    tbody.appendChild(tr);
  });
}

function parseCopyIds(value) {
  const parts = value.split(",").map(p => p.trim()).filter(Boolean);
  const ids = [];
  for (const p of parts) {
    const n = Number(p);
    if (!Number.isInteger(n) || n <= 0) {
      return { error: `некорректный ID экземпляра: "${p}"` };
    }
    if (ids.includes(n)) {
      return { error: `экземпляр ${n} указан дважды` };
    }
    ids.push(n);
  }
  if (ids.length === 0) {
    return { error: "не указан ни один экземпляр" };
  }
  return { ids };
}

function formatNow() {
  return new Date().toISOString().slice(0, 19).replace("T", " ");
}

document.getElementById("searchInput").addEventListener("input", (event) => {
  renderCopies(event.target.value);
});

document.getElementById("bookingForm").addEventListener("submit", (event) => {
  event.preventDefault();

  const message = document.getElementById("formMessage");
  const clientId = Number(document.getElementById("clientId").value);
  const parsed = parseCopyIds(document.getElementById("copyIds").value);

  if (!Number.isInteger(clientId) || clientId <= 0) {
    message.textContent = "Ошибка: некорректный ID клиента. Бронь отменена (ROLLBACK).";
    message.className = "message error";
    return;
  }

  if (parsed.error) {
    message.textContent = `Ошибка: ${parsed.error}. Бронь отменена (ROLLBACK).`;
    message.className = "message error";
    return;
  }

  const selected = [];
  for (const id of parsed.ids) {
    const item = copies.find(c => c.copyId === id);
    if (!item) {
      message.textContent = `Ошибка: экземпляр ${id} не найден. Бронь отменена (ROLLBACK).`;
      message.className = "message error";
      return;
    }
    if (item.status !== "available") {
      message.textContent = `Ошибка: экземпляр ${id} недоступен (${statusLabels[item.status]}). Бронь отменена (ROLLBACK).`;
      message.className = "message error";
      return;
    }
    selected.push(item);
  }

  const now = formatNow();
  selected.forEach(item => {
    item.status = "rented";
    events.push({ time: now, type: "бронь создана", copyId: null });
    events.push({ time: now, type: "экземпляр выдан", copyId: item.copyId });
  });

  bookings.push({
    bookingId: nextBookingId++,
    clientId,
    copyIds: selected.map(i => i.copyId),
    createdAt: now
  });

  message.textContent = `Бронь оформлена: клиент ${clientId}, экземпляры ${selected.map(i => i.copyId).join(", ")} (COMMIT).`;
  message.className = "message ok";

  renderCopies(document.getElementById("searchInput").value);
  renderBookings();
  renderEvents();
});

renderCopies();
renderBookings();
renderEvents();
