const shop = db.getSiblingDB("inventoryDB");
shop.products.drop();
shop.products.insertOne({ _id: 1, name: "Laptop", stock: 10 });

function reserve(id, qty) {
  const r = shop.products.updateOne(
    { _id: id, stock: { $gte: qty } },
    { $inc: { stock: -qty } });
  print("Reserve " + qty + ": " + (r.modifiedCount === 1 ? "success" : "insufficient stock"));
}

reserve(1, 2);
reserve(1, 99);
printjson(shop.products.findOne({ _id: 1 }));
