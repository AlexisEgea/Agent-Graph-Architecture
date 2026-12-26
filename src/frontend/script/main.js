/** Application entry: open the WebSocket and show incoming events. */

const eventList = document.getElementById("event-list");
const protocol = window.location.protocol === "https:" ? "wss" : "ws";
const socket = new WebSocket(`${protocol}://${window.location.host}/ws`);

socket.addEventListener("message", (event) => {
  const payload = JSON.parse(event.data);
  const line = document.createElement("p");
  line.className = "event-line";
  line.textContent = payload.content ?? "";
  eventList.appendChild(line);
});
