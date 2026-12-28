db = db.getSiblingDB("hospital_db");
db.clinical_notes.drop();


db.createCollection("clinical_notes", {
  validator: { $jsonSchema: {
    bsonType: "object",
    required: ["patientId", "visitId", "noteType", "diagnosis", "createdAt"],
    properties: {
      patientId: { bsonType: "int" },
      visitId:   { bsonType: "int" },
      noteType:  { enum: ["consultation", "lab_report", "imaging"] },
      diagnosis: { bsonType: "string" },
      createdAt: { bsonType: "date" }
    }
  }}
});

// Documents of different shapes
db.clinical_notes.insertMany([
  // Shape 1: consultation (symptoms + vitals)
  { patientId: NumberInt(1), visitId: NumberInt(1), noteType: "consultation", diagnosis: "Hypertension",
    symptoms: ["headache", "dizziness"], vitals: { bp: "150/95", pulse: 88, temp: 98.4 },
    advice: "Reduce salt intake", createdAt: new Date() },
  { patientId: NumberInt(4), visitId: NumberInt(4), noteType: "consultation", diagnosis: "Diabetes",
    symptoms: ["thirst", "fatigue"], vitals: { bp: "130/85", pulse: 80, temp: 98.6 },
    followUpDays: 30, createdAt: new Date() },
  { patientId: NumberInt(5), visitId: NumberInt(5), noteType: "consultation", diagnosis: "Migraine",
    symptoms: ["light sensitivity", "nausea"], vitals: { bp: "120/80", pulse: 76, temp: 98.2 },
    createdAt: new Date() },
  // Shape 2: lab report (list of tests)
  { patientId: NumberInt(4), visitId: NumberInt(4), noteType: "lab_report", diagnosis: "Diabetes",
    labName: "City Labs",
    tests: [ { name: "HbA1c", value: 8.1, unit: "%" }, { name: "Fasting glucose", value: 165, unit: "mg/dL" } ],
    createdAt: new Date() },
  // Shape 3: imaging (scan details)
  { patientId: NumberInt(2), visitId: NumberInt(2), noteType: "imaging", diagnosis: "Fracture",
    scan: { type: "X-ray", bodyPart: "Left wrist", findings: "Hairline fracture of radius" },
    createdAt: new Date() }
]);
print("Total notes: " + db.clinical_notes.countDocuments());

// Validation in action: an invalid noteType is rejected
try {
  db.clinical_notes.insertOne({ patientId: NumberInt(1), visitId: NumberInt(1), noteType: "gossip",
                                diagnosis: "Test", createdAt: new Date() });
} catch (e) { print("Validation error: " + e.message); }

// Query by diagnosis
print("--- Diagnosis = Diabetes ---");
printjson(db.clinical_notes.find({ diagnosis: "Diabetes" }, { _id: 0, noteType: 1, diagnosis: 1 }).toArray());

// Query the part of the structure that only some documents have
print("--- Lab reports (tests field) ---");
printjson(db.clinical_notes.find({ noteType: "lab_report" }, { _id: 0, labName: 1, tests: 1 }).toArray());

// Count of notes per type
printjson(db.clinical_notes.aggregate([ { $group: { _id: "$noteType", count: { $sum: 1 } } } ]).toArray());
