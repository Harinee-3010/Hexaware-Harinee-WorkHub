db = db.getSiblingDB("insuranceDB");
db.dropDatabase();
db.communications.insertMany([
  { customerId: 1, type: "Complaint", subject: "Wrong premium",
    resolved: false, createdAt: ISODate("2026-12-10") },
  { customerId: 2, type: "Complaint", subject: "Claim delay",
    resolved: false, createdAt: ISODate("2026-12-14") },
  { customerId: 3, type: "Complaint", subject: "Address change",
    resolved: true,  createdAt: ISODate("2026-12-02") },
  { customerId: 1, type: "Enquiry",   subject: "Add rider",
    resolved: false, createdAt: ISODate("2026-12-18") }
]);

db.createView("vw_unresolved_complaints", "communications", [
  { $match: { type: "Complaint", resolved: false } },
  { $project: { _id: 0, customerId: 1, subject: 1, createdAt: 1 } }
]);

printjson(db.vw_unresolved_complaints.find().sort({ createdAt: 1 }).toArray());
