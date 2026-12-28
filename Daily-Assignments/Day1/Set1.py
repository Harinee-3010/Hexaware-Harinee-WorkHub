import csv
import time
from datetime import datetime
from collections import deque

with open("orders.csv", "r") as f:
    orders = list(csv.DictReader(f))

for o in orders:
    o["orderId"] = int(o["orderId"])
    o["amount"] = float(o["amount"])

# TASK 1: LINEAR SEARCH AND BINARY SEARCH

def linear_search(data, target):
    for o in data:
        if o["orderId"] == target:
            return o
    return None

def binary_search(data, target):
    low, high = 0, len(data)-1
    while low <= high:
        mid = (low+high)//2
        if data[mid]["orderId"] == target:
            return data[mid]
        elif data[mid]["orderId"] < target:
            low = mid+1
        else:
            high = mid-1
    return None

sorted_orders = sorted(orders, key=lambda x: x["orderId"])
target = 100050
print("\nTASK 1: SEARCHING")
print("Linear:", linear_search(orders, target))
print("Binary:", binary_search(sorted_orders, target))

start = time.perf_counter()
for i in range(0, 50000, 50):
    linear_search(orders, orders[i]["orderId"])
linear_time = time.perf_counter()-start

start = time.perf_counter()
for i in range(0, 50000, 50):
    binary_search(sorted_orders, orders[i]["orderId"])
binary_time = time.perf_counter()-start

print("Linear Search Time:", round(linear_time, 5))
print("Binary Search Time:", round(binary_time, 5))

# TASK 2: SORTING ALGORITHMS

data = orders[:10000]

def bubble_sort(arr):
    arr = arr.copy()
    for i in range(len(arr)):
        swapped = False
        for j in range(len(arr)-i-1):
            if arr[j]["amount"] < arr[j+1]["amount"]:
                arr[j], arr[j+1] = arr[j+1], arr[j]
                swapped = True
        if i < 3:
            print("Bubble Pass", i+1,
                  [x["amount"] for x in arr[:5]])
        if not swapped:
            break
    return arr

def merge_sort(arr):
    if len(arr) <= 1:
        return arr
    mid = len(arr)//2
    left = merge_sort(arr[:mid])
    right = merge_sort(arr[mid:])
    result = []
    i = j = 0
    while i < len(left) and j < len(right):
        if left[i]["amount"] >= right[j]["amount"]:
            result.append(left[i])
            i += 1
        else:
            result.append(right[j])
            j += 1
    return result + left[i:] + right[j:]

print("\nTASK 2: SORTING")

start = time.perf_counter()
bubble_result = bubble_sort(data)
bubble_time = time.perf_counter()-start

start = time.perf_counter()
merge_result = merge_sort(data)
merge_time = time.perf_counter()-start

start = time.perf_counter()
builtin_result = sorted(data, key=lambda x: x["amount"], reverse=True)
builtin_time = time.perf_counter()-start

print("Bubble Sort Time:", round(bubble_time, 5))
print("Merge Sort Time:", round(merge_time, 5))
print("Built-in Sort Time:", round(builtin_time, 5))
print("Sorted Successfully:", 
      bubble_result[0]["amount"] >= bubble_result[-1]["amount"],
      merge_result[0]["amount"] >= merge_result[-1]["amount"],
      builtin_result[0]["amount"] >= builtin_result[-1]["amount"])

# TASK 3: DUPLICATE ORDER DETECTION

print("\nTASK 3: DUPLICATE DETECTION")

seen = {}
duplicates = []

for o in orders:
    minute = datetime.strptime(
        o["createdAt"], "%Y-%m-%d %H:%M:%S"
    ).strftime("%Y-%m-%d %H:%M")

    key = (o["customerId"], o["amount"], minute)

    if key in seen:
        duplicates.append(o)
    else:
        seen[key] = o

print("Duplicate Orders:", len(duplicates))
print("Duplicate Records:", duplicates[:5])

# TASK 4: STACK AND QUEUE

print("\nTASK 4: STACK AND QUEUE")

class Stack:
    def __init__(self):
        self.items = []

    def push(self, item):
        self.items.append(item)

    def pop(self):
        return self.items.pop() if self.items else None

class Queue:
    def __init__(self):
        self.items = []

    def enqueue(self, item):
        self.items.append(item)

    def dequeue(self):
        return self.items.pop(0) if self.items else None

# Custom Stack
s = Stack()
s.push("Order 101")
s.push("Order 102")
print("Undo Order:", s.pop())

# Built-in Stack
builtin_stack = []
builtin_stack.append("Order 101")
builtin_stack.append("Order 102")
print("Built-in Stack:", builtin_stack.pop())

# Custom Queue
q = Queue()
q.enqueue("Order 101")
q.enqueue("Order 102")
print("Dispatch Order:", q.dequeue())

# Built-in Queue
builtin_queue = deque()
builtin_queue.append("Order 101")
builtin_queue.append("Order 102")
print("Built-in Queue:", builtin_queue.popleft())

# TASK 5: GREEDY AND DYNAMIC PROGRAMMING

print("\nTASK 5: REFUND CALCULATION")

def greedy(amount, coins):
    result = []
    for coin in sorted(coins, reverse=True):
        while amount >= coin:
            amount -= coin
            result.append(coin)
    return result

def dynamic_programming(amount, coins):
    dp = [float("inf")] * (amount+1)
    dp[0] = 0

    for i in range(1, amount+1):
        for coin in coins:
            if coin <= i:
                dp[i] = min(dp[i], dp[i-coin]+1)

    result = []
    i = amount

    while i > 0:
        for coin in coins:
            if coin <= i and dp[i] == dp[i-coin]+1:
                result.append(coin)
                i -= coin
                break

    return result

# Normal refund
coins = [1, 5, 10, 20, 50, 100, 200, 500]
amount = 786

print("Greedy Refund:", greedy(amount, coins))
print("Minimum Notes/Coins:", len(greedy(amount, coins)))

# Greedy failure example
coins = [1, 3, 4]
amount = 6

print("Greedy Failure Example:", greedy(amount, coins))
print("Dynamic Programming Result:",
      dynamic_programming(amount, coins))
print("Minimum Coins:", len(dynamic_programming(amount, coins)))

print("\nALL TASKS COMPLETED!")
