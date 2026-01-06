module.exports = (sequelize, DataTypes) => {
  return sequelize.define("SosLog", {
    status: {
      type: DataTypes.ENUM("TRIGGERED", "ACKNOWLEDGED"),
      defaultValue: "TRIGGERED",
    },
  });
};
