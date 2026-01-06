const express = require("express");
const router = express.Router();
const db = require("../models");

module.exports = (io) => {

  // Trigger SOS
  router.post("/trigger", async (req, res) => {
    try {
      const { userId } = req.body;

      const sos = await db.SosLog.create({
        user_id: userId,
      });

      // Emit SOS to all admins
      io.emit("ADMIN_SOS_ALERT", {
        sosId: sos.id,
        userId,
        time: new Date(),
      });

      res.json({ message: "SOS Triggered" });
    } catch (error) {
      res.status(500).json({ error: "SOS failed" });
    }
  });

  return router;
};
