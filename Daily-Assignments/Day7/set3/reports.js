db = db.getSiblingDB("returnsDB");
db.dropDatabase();

db.products.insertMany([{_id:1,name:"Laptop"},{_id:2,name:"Headphones"},{_id:3,name:"Backpack"},{_id:4,name:"Bottle"}]);
const ret = (id,prod,qty) => ({_id:id,productId:prod,qty:qty});
db.returns.insertMany([ret(1,1,1),ret(2,2,3),ret(3,3,2),ret(4,4,8),ret(5,2,2),ret(6,1,2)]);
const fb = (id,reason,rating) => ({returnId:id,reason:reason,rating:rating});
db.returnsFeedback.insertMany([fb(1,"Screen fault",2),fb(2,"No sound",1),fb(4,"Leaking",2),fb(6,"Battery issue",3)]);

print("1. Returns with feedback (like LEFT JOIN)");
printjson(db.returns.aggregate([
  {$lookup:{from:"returnsFeedback",localField:"_id",foreignField:"returnId",as:"feedback"}}
]).toArray());

print("2. Feedback with product name (like INNER JOIN)");
printjson(db.returnsFeedback.aggregate([
  {$lookup:{from:"returns",localField:"returnId",foreignField:"_id",as:"r"}},
  {$unwind:"$r"},
  {$lookup:{from:"products",localField:"r.productId",foreignField:"_id",as:"p"}},
  {$unwind:"$p"},
  {$project:{_id:0,returnId:1,product:"$p.name",reason:1,rating:1}}
]).toArray());

print("3. Returns with no feedback (like LEFT JOIN + IS NULL)");
printjson(db.returns.aggregate([
  {$lookup:{from:"returnsFeedback",localField:"_id",foreignField:"returnId",as:"feedback"}},
  {$match:{feedback:{$size:0}}}
]).toArray());
