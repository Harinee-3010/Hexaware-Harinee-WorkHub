db = db.getSiblingDB("insuranceDB");
db.claimsNotes.drop();

function note(id, status, category, filed, settled, text) {
  const doc = { claimId: id, status: status, damageCategory: category,
                filedDate: ISODate(filed), note: text };
  if (settled) doc.settledDate = ISODate(settled);
  return doc;
}

db.claimsNotes.insertMany([
  note(501, "Settled",  "Hospitalisation",  "2026-03-10", "2026-03-22", "Bills verified"),
  note(502, "Settled",  "Vehicle collision", "2026-05-02", "2026-05-20", "Bumper replaced"),
  note(503, "Settled",  "Hospitalisation",  "2026-07-18", "2026-08-17", "Surgery claim"),
  note(504, "Rejected", "Vehicle collision", "2025-12-05", null, "Licence expired"),
  note(505, "Pending",  "Vehicle collision", "2026-10-09", null, "Awaiting survey"),
  note(506, "Settled",  "Water damage",     "2026-11-20", "2026-12-04", "Pipe burst")
]);

print("1. Claims per status");
printjson(db.claimsNotes.aggregate([
  { $match: { status: { $in: ["Settled", "Pending", "Rejected"] } } },
  { $group: { _id: "$status", claims: { $sum: 1 } } },
  { $sort: { claims: -1, _id: 1 } }
]).toArray());

print("2. Average settlement time (days) by damage category");
printjson(db.claimsNotes.aggregate([
  { $match: { status: "Settled" } },
  { $group: { _id: "$damageCategory", avgDays: { $avg: { $dateDiff: {
      startDate: "$filedDate", endDate: "$settledDate", unit: "day" } } } } },
  { $sort: { avgDays: -1 } }
]).toArray());

print("3. Top three damage categories by claim count");
printjson(db.claimsNotes.aggregate([
  { $match: { damageCategory: { $exists: true } } },
  { $group: { _id: "$damageCategory", claims: { $sum: 1 } } },
  { $sort: { claims: -1, _id: 1 } },
  { $limit: 3 }
]).toArray());
