const bank = db.getSiblingDB("day8BankDB");
bank.accounts.drop();
bank.accounts.insertMany([
  { _id: 1, holder: "Arun",  balance: 10000, status: "Active" },
  { _id: 2, holder: "Priya", balance: 5000,  status: "Active" }
]);

function transfer(from, to, amount, fail) {
  const session = db.getMongo().startSession();
  const acc = session.getDatabase("day8BankDB").accounts;
  session.startTransaction({ readConcern: { level: "snapshot" },
                             writeConcern: { w: "majority" } });
  try {
    const debit = acc.updateOne(
      { _id: from, status: "Active", balance: { $gte: amount } },
      { $inc: { balance: -amount } });
    if (debit.modifiedCount !== 1) throw new Error("Debit refused");
    if (fail) throw new Error("Deliberate failure after debit");
    const credit = acc.updateOne(
      { _id: to, status: "Active" }, { $inc: { balance: amount } });
    if (credit.modifiedCount !== 1) throw new Error("Credit refused");
    session.commitTransaction();
    print("Committed");
  } catch (e) {
    session.abortTransaction();
    print("Aborted: " + e.message);
  } finally {
    session.endSession();
  }
}

transfer(1, 2, 1000, false);
transfer(1, 2, 2000, true);
printjson(bank.accounts.find().toArray());
