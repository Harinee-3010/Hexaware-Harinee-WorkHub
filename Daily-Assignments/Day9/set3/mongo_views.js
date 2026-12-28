db = db.getSiblingDB("telecomDB");
db.dropDatabase();
db.notificationLog.insertMany([
  { subscriberId: 1, message: "Low balance",     read: false },
  { subscriberId: 1, message: "Validity ending", read: false },
  { subscriberId: 2, message: "Recharge done",   read: true  },
  { subscriberId: 4, message: "Low balance",     read: false }
]);

db.createView("vw_unread_count", "notificationLog", [
  { $group: { _id: "$subscriberId",
              unreadCount: { $sum: { $cond: ["$read", 0, 1] } } } },
  { $project: { _id: 0, subscriberId: "$_id", unreadCount: 1 } },
  { $sort: { subscriberId: 1 } }
]);

printjson(db.vw_unread_count.find().toArray());
