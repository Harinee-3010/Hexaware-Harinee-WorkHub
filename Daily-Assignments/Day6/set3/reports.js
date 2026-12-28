db = db.getSiblingDB("telecomDB");
db.usageEvents.drop();

function event(sub, circle, tower, start, minutes, mb) {
  return { subscriberId: sub, circle: circle, towerId: tower,
           startTime: ISODate(start), sessionMin: minutes, dataMb: mb };
}

db.usageEvents.insertMany([
  event(1, "Tamil Nadu", "CHN-T01", "2026-10-05T09:00:00Z", 30, 900),
  event(1, "Tamil Nadu", "CHN-T01", "2026-10-18T20:00:00Z", 45, 1500),
  event(2, "Karnataka", "BLR-T01", "2026-10-07T13:00:00Z", 60, 1000),
  event(3, "Maharashtra", "MUM-T01", "2026-10-12T09:00:00Z", 20, 3000),
  event(3, "Maharashtra", "MUM-T01", "2026-10-25T20:00:00Z", 35, 2600),
  event(4, "Tamil Nadu", "CHN-T01", "2026-10-15T20:00:00Z", 90, 4000),
  event(5, "Karnataka", "BLR-T01", "2026-10-20T13:00:00Z", 120, 7000),
  event(6, "Maharashtra", "MUM-T01", "2026-10-22T09:00:00Z", 25, 500),
  event(1, "Tamil Nadu", "CHN-T01", "2026-11-04T20:00:00Z", 40, 1200),
  event(2, "Karnataka", "BLR-T01", "2026-11-09T13:00:00Z", 50, 2500),
  event(4, "Tamil Nadu", "CHN-T01", "2026-11-14T09:00:00Z", 75, 3500),
  event(5, "Karnataka", "BLR-T01", "2026-11-19T20:00:00Z", 150, 11000),
  event(6, "Maharashtra", "MUM-T01", "2026-11-23T13:00:00Z", 15, 700),
  event(3, "Maharashtra", "MUM-T01", "2026-11-27T20:00:00Z", 55, 4200)
]);

const period = { $match: { startTime: {
  $gte: ISODate("2026-10-01T00:00:00Z"), $lt: ISODate("2026-12-01T00:00:00Z") } } };

print("1. Hourly usage (UTC)");
printjson(db.usageEvents.aggregate([
  period,
  { $group: { _id: { $hour: "$startTime" }, sessions: { $sum: 1 },
              totalMb: { $sum: "$dataMb" } } },
  { $sort: { _id: 1 } }
]).toArray());

print("2. Average session length (minutes) by circle");
printjson(db.usageEvents.aggregate([
  period,
  { $group: { _id: "$circle", avgMin: { $avg: "$sessionMin" } } },
  { $sort: { avgMin: -1 } },
  { $project: { avgMin: { $round: ["$avgMin", 2] } } }
]).toArray());

print("3. Busiest cell tower (by session count, then data)");
printjson(db.usageEvents.aggregate([
  period,
  { $group: { _id: "$towerId", sessions: { $sum: 1 }, totalMb: { $sum: "$dataMb" } } },
  { $sort: { sessions: -1, totalMb: -1 } },
  { $limit: 1 }
]).toArray());
