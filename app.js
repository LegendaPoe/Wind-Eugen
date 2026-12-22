const films = [
  { copyId: 1, title: "Северный ветер", inventory: "INV-001", status: "available" },
  { copyId: 2, title: "Северный ветер", inventory: "INV-002", status: "rented" },
  { copyId: 3, title: "Город на воде", inventory: "INV-003", status: "available" },
  { copyId: 4, title: "Город на воде", inventory: "INV-004", status: "available" },
  { copyId: 5, title: "Звездный путь домой", inventory: "INV-005", status: "rented" },
  { copyId: 6, title: "Звездный путь домой", inventory: "INV-006", status: "available" },
  { copyId: 7, title: "Смех в полночь", inventory: "INV-007", status: "available" }
];

const events = [
  { time: "2024-11-01 00:00:00", type: "бронь создана", copyId: null },
  { time: "2024-11-09 00:00:00", type: "экземпляр возвращен", copyId: 1 },
  { time: "2024-11-11 00:00:00", type: "экземпляр возвращен", copyId: 2 },
  { time: "2024-11-12 14:30:00", type: "бронь создана", copyId: null },
  { time: "2024-11-25 00:00:00", type: "бронь создана", copyId: null }
];

const statusLabels = {
  available: "Доступен",
  rented: "На выдаче",
  maintenance: "На обслуживании"
};

function renderFilms(filterText = "") {
  const list = document.getElementById("filmsList");
  list.innerHTML = "";

  const query = filterText.trim().toLowerCase();
  const filtered = films.filter(f => f.title.toLowerCase().includes(query));

  if (filtered.length === 0) {
    const li = document.createElement("li");
    li.textContent = "Экземпляры не найдены";
    list.appendChild(li);
    return;
  }

  filtered.forEach(f => {
    const li = document.createElement("li");
    li.innerHTML = `
      <span>${f.title} (экземпляр ${f.copyId}, ${f.inventory})</span>
      <span class="status-${f.status}">${statusLabels[f.status]}</span>
    `;
    list.appendChild(li);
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

document.getElementById("searchInput").addEventListener("input", (event) => {
  renderFilms(event.target.value);
});

document.getElementById("bookingForm").addEventListener("submit", (event) => {
  event.preventDefault();

  const copyId = Number(document.getElementById("copyId").value);
  const message = document.getElementById("formMessage");
  const item = films.find(f => f.copyId === copyId);

  if (!item) {
    message.textContent = `Ошибка: экземпляр ${copyId} не найден. Бронь отменена (ROLLBACK).`;
    message.className = "message error";
    return;
  }

  if (item.status !== "available") {
    message.textContent = `Ошибка: экземпляр ${copyId} недоступен (${statusLabels[item.status]}). Бронь отменена (ROLLBACK).`;
    message.className = "message error";
    return;
  }

  item.status = "rented";
  message.textContent = `Бронь на экземпляр ${copyId} оформлена (COMMIT).`;
  message.className = "message ok";

  renderFilms(document.getElementById("searchInput").value);
});

renderFilms();
renderEvents();
