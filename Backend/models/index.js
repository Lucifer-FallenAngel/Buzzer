const { sequelize } = require("../config/db");
const { DataTypes } = require("sequelize");

const User = require("./User")(sequelize, DataTypes);
const SosLog = require("./SosLog")(sequelize, DataTypes);

User.hasMany(SosLog, { foreignKey: "user_id" });
SosLog.belongsTo(User, { foreignKey: "user_id" });

module.exports = {
  sequelize,
  User,
  SosLog,
};
