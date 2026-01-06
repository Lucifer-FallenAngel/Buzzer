const express = require("express");
const http = require("http");
const { Server } = require("socket.io");
const cors = require("cors");
require("dotenv").config();

const { connectDB } = require("./config/db");
const db = require("./models");

const app = express();
const server = http.createServer(app);

const io = new Server(server, {
  cors: { origin: "*" },
});

app.use(cors());
app.use(express.json());

// Connect DB
connectDB();

// Sync tables
db.sequelize.sync().then(() => {
  console.log("✅ Tables Synced");
});

// Routes
const sosRoutes = require("./routes/sos.routes")(io);
app.use("/api/sos", sosRoutes);

// Socket.IO
io.on("connection", (socket) => {
  console.log("🟢 Socket connected:", socket.id);

  socket.on("SOS_TRIGGERED", async (data) => {
    try {
      console.log("🚨 SOS RECEIVED:", data);

      const sos = await db.SosLog.create({
        user_id: data.userId,
      });

      io.emit("ADMIN_SOS_ALERT", {
        sosId: sos.id,
        userId: data.userId,
        time: new Date(),
      });

      console.log("✅ SOS stored & alert sent");
    } catch (err) {
      console.error("❌ SOS error:", err);
    }
  });

  socket.on("disconnect", () => {
    console.log("🔴 Socket disconnected");
  });
});

// Start Server
const PORT = process.env.PORT || 3000;
server.listen(PORT, () => {
  console.log(`🚀 Server running on port ${PORT}`);
});
