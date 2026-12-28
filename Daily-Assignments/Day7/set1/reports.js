db = db.getSiblingDB("logisticsDB");
db.dropDatabase();

db.carriers.insertMany([{_id:1,name:"BlueDart"},{_id:2,name:"Delhivery"},{_id:3,name:"DTDC"},{_id:4,name:"Ekart"}]);
db.customers.insertMany([{_id:1,name:"Arun"},{_id:2,name:"Priya"},{_id:3,name:"Rahul"},{_id:4,name:"Sneha"}]);
const s = (id,cust,carr,delay,cost) => ({_id:id,customerId:cust,carrierId:carr,delayDays:delay,cost:cost});
db.shipments.insertMany([s(101,1,1,4,500),s(102,1,2,0,700),s(103,1,3,1,900),s(104,1,1,0,650),
                         s(105,2,2,6,800),s(106,2,3,0,400),s(107,3,1,3,750),s(108,3,2,null,600)]);
db.events.insertMany([{shipmentId:101,type:"Delivered"},{shipmentId:102,type:"Delivered"},
  {shipmentId:103,type:"Delivered"},{shipmentId:105,type:"Delayed"},
  {shipmentId:105,type:"Delivered"},{shipmentId:108,type:"Dispatched"}]);

print("1. Shipments with delivery events");
printjson(db.shipments.aggregate([
  {$lookup:{from:"events",localField:"_id",foreignField:"shipmentId",as:"events"}}
]).toArray());

print("2. Customers with their shipments");
printjson(db.customers.aggregate([
  {$lookup:{from:"shipments",localField:"_id",foreignField:"customerId",as:"shipments"}}
]).toArray());

print("3. Carriers with delay statistics");
printjson(db.carriers.aggregate([
  {$lookup:{from:"shipments",localField:"_id",foreignField:"carrierId",as:"s"}},
  {$project:{name:1,total:{$size:"$s"},avgDelay:{$avg:"$s.delayDays"},maxDelay:{$max:"$s.delayDays"}}}
]).toArray());
