const air = db.getSiblingDB("airlineDB");
air.seats.drop();
air.bookings.drop();
air.seats.insertOne({ _id: "AI101-12A", status: "Available" });
air.createCollection("bookings");

function book(seatId, passenger) {
  const session = db.getMongo().startSession();
  const sdb = session.getDatabase("airlineDB");
  session.startTransaction();
  try {
    const seat = sdb.seats.updateOne(
      { _id: seatId, status: "Available" }, { $set: { status: "Booked" } });
    if (seat.modifiedCount !== 1) throw new Error("Seat is not available");
    sdb.bookings.insertOne({ seatId: seatId, passenger: passenger });
    session.commitTransaction();
    print(passenger + ": booked");
  } catch (e) {
    session.abortTransaction();
    print(passenger + ": " + e.message);
  } finally {
    session.endSession();
  }
}

book("AI101-12A", "Kiran");
book("AI101-12A", "Ravi");
printjson(air.bookings.find({}, { _id: 0 }).toArray());
