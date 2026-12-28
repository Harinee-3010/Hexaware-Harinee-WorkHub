db = db.getSiblingDB("bankDB");
db.dropDatabase();

db.customers.insertMany([{_id:1,name:"Arun"},{_id:2,name:"Priya"},{_id:3,name:"Rahul"},{_id:4,name:"Sneha"}]);
const loan = (id,cust,amt) => ({_id:id,customerId:cust,amount:amt});
db.loans.insertMany([loan(101,1,500000),loan(102,1,200000),loan(103,2,300000),
                     loan(104,3,800000),loan(105,4,100000),loan(106,3,900000)]);
const pay = (id,d,amt) => ({loanId:id,paidDate:ISODate(d),amount:amt});
db.repayments.insertMany([
  pay(101,"2026-11-05",10000),pay(101,"2026-12-05",10000),
  pay(103,"2026-06-05",8000),pay(103,"2026-07-05",8000),
  pay(104,"2026-12-05",20000),pay(105,"2026-10-05",5000),pay(106,"2026-12-05",25000)]);

const customer = {$lookup:{from:"customers",localField:"customerId",foreignField:"_id",as:"customer"}};

print("1. Loans with customer");
printjson(db.loans.aggregate([customer, {$unwind:"$customer"}]).toArray());

print("2. Loans with customer and total repaid");
printjson(db.loans.aggregate([
  customer, {$unwind:"$customer"},
  {$lookup:{from:"repayments",localField:"_id",foreignField:"loanId",as:"r"}},
  {$project:{customer:"$customer.name",amount:1,repaid:{$sum:"$r.amount"}}}
]).toArray());

print("3. Last repayment for each loan");
printjson(db.loans.aggregate([
  {$lookup:{from:"repayments",localField:"_id",foreignField:"loanId",
            pipeline:[{$sort:{paidDate:-1}},{$limit:1}],as:"lastRepayment"}},
  {$unwind:{path:"$lastRepayment",preserveNullAndEmptyArrays:true}}
]).toArray());
