from collections import deque

# TASK 1: BST OF HUB CODES AND TREE HEIGHT
print("\nTASK 1: BST OF HUB CODES")

class Node:
    def __init__(self, key):
        self.key = key
        self.left = None
        self.right = None

class HubBST:
    def __init__(self):
        self.root = None

    def insert(self, key):
        if self.root is None:
            self.root = Node(key)
            return
        cur = self.root
        while True:
            if key == cur.key:
                return
            if key < cur.key:
                if cur.left is None:
                    cur.left = Node(key)
                    return
                cur = cur.left
            else:
                if cur.right is None:
                    cur.right = Node(key)
                    return
                cur = cur.right

    def search(self, key):
        cur = self.root
        steps = 0
        while cur:
            steps += 1
            if key == cur.key:
                return True, steps
            cur = cur.left if key < cur.key else cur.right
        return False, steps

    def height(self, node="root"):
        if node == "root":
            node = self.root
        if node is None:
            return 0
        return 1 + max(self.height(node.left), self.height(node.right))

hubs_random = ["MAA", "DEL", "BOM", "CCU", "BLR", "HYD", "PNQ", "AMD", "JAI", "LKO"]
hubs_sorted = sorted(hubs_random)

t1, t2 = HubBST(), HubBST()
for h in hubs_random:
    t1.insert(h)
for h in hubs_sorted:
    t2.insert(h)

print("Insertion order (mixed) :", hubs_random)
print("Height (mixed order)    :", t1.height())
print("Insertion order (sorted):", hubs_sorted)
print("Height (sorted order)   :", t2.height())
print("Search 'PNQ' (mixed)    :", t1.search("PNQ"))
print("Search 'PNQ' (sorted)   :", t2.search("PNQ"))
print("Search 'XYZ' (sorted)   :", t2.search("XYZ"))
print("Empty tree height       :", HubBST().height())

# TASK 2: PARCEL TRACKING LOOKUP AND DOUBLE-SCAN CHECK
print("\nTASK 2: PARCEL TRACKING WITH HASH MAP")

scans = [
    ("TRK1001", "MAA"), ("TRK1002", "DEL"), ("TRK1001", "BLR"),
    ("TRK1003", "MAA"), ("TRK1001", "MAA"), ("TRK1002", "DEL"),
    ("TRK1004", "HYD"), ("TRK1003", "MAA"), ("TRK1003", "MAA"),
]

parcel_history = {}          # tracking number -> {hub: scan count}
double_scans = {}
for tracking, hub in scans:
    hubs = parcel_history.setdefault(tracking, {})
    hubs[hub] = hubs.get(hub, 0) + 1
    if hubs[hub] > 1:
        double_scans[(tracking, hub)] = hubs[hub]

print("Parcel history:")
for k, v in parcel_history.items():
    print(" ", k, "->", v)
print("Scanned more than once at same hub:")
for (tracking, hub), count in double_scans.items():
    print("  ", tracking, "at", hub, "->", count, "scans")
print("Lookup TRK1004:", parcel_history.get("TRK1004"))
print("Lookup TRK9999:", parcel_history.get("TRK9999"))

# TASK 3: HUB NETWORK USING ADJACENCY LIST
print("\nTASK 3: HUB NETWORK (BFS AND DFS)")

network = {
    "MAA": ["BLR", "HYD", "CCU"],
    "BLR": ["MAA", "HYD", "BOM"],
    "HYD": ["MAA", "BLR", "PNQ", "DEL"],
    "BOM": ["BLR", "PNQ", "AMD"],
    "PNQ": ["HYD", "BOM"],
    "AMD": ["BOM", "DEL", "JAI"],
    "DEL": ["HYD", "AMD", "JAI", "LKO"],
    "JAI": ["AMD", "DEL"],
    "LKO": ["DEL", "CCU"],
    "CCU": ["MAA", "LKO"],
}

def fewest_hops(graph, src, dst):
    parent = {src: None}
    q = deque([src])
    while q:
        u = q.popleft()
        if u == dst:
            path = []
            while u is not None:
                path.append(u)
                u = parent[u]
            return path[::-1]
        for v in graph[u]:
            if v not in parent:
                parent[v] = u
                q.append(v)
    return None

def reachable_dfs(graph, start):
    visited, order = set(), []
    stack = [start]
    while stack:
        u = stack.pop()
        if u in visited:
            continue
        visited.add(u)
        order.append(u)
        for v in reversed(graph[u]):
            if v not in visited:
                stack.append(v)
    return order

print("Adjacency list:")
for hub, nbrs in network.items():
    print(" ", hub, "->", nbrs)
route = fewest_hops(network, "MAA", "JAI")
print("Fewest-hop route MAA -> JAI:", route, "| hops =", len(route) - 1)
route = fewest_hops(network, "PNQ", "LKO")
print("Fewest-hop route PNQ -> LKO:", route, "| hops =", len(route) - 1)
reach = reachable_dfs(network, "DEL")
print("Hubs reachable from central depot DEL (DFS):", reach)
print("Count:", len(reach) - 1, "other hubs")

# Disconnected hub check
network["GOI"] = []
print("Route MAA -> GOI (isolated):", fewest_hops(network, "MAA", "GOI"))

# TASK 4: BEST 4-HOUR WINDOW BY AVERAGE
print("\nTASK 4: BEST 4-HOUR DELIVERY WINDOW")

def best_window_average(counts, k):
    if len(counts) < k:
        return None
    window = sum(counts[:k])
    best, best_start = window, 0
    for i in range(k, len(counts)):
        window += counts[i] - counts[i - k]
        if window > best:
            best, best_start = window, i - k + 1
    return best_start, best / k

hourly = [40, 55, 70, 90, 130, 180, 220, 260, 240, 200, 170, 150,
          160, 190, 230, 280, 310, 290, 240, 180, 120, 80, 60, 45]
result = best_window_average(hourly, 4)
print("Hourly parcel counts:", hourly)
print("Best window starts at hour", result[0], "ends at hour", result[0] + 3)
print("Values :", hourly[result[0]:result[0] + 4])
print("Average:", result[1])
print("Fewer than 4 readings:", best_window_average([10, 20], 4))

# TASK 5: PALINDROME OF HUB CODES USING TWO POINTERS
print("\nTASK 5: PALINDROME ROUTE CHECK")

def is_route_palindrome(route):
    # split the description into hub codes, ignoring case and separators
    hubs, word = [], ""
    for ch in route:
        if ch.isalnum():
            word += ch.lower()
        elif word:
            hubs.append(word)
            word = ""
    if word:
        hubs.append(word)
    left, right = 0, len(hubs) - 1
    while left < right:
        if hubs[left] != hubs[right]:
            return False
        left += 1
        right -= 1
    return True

tests = ["MAA-DEL-BOM-DEL-MAA",
         "maa > del > bom > Del > MAA",
         "MAA-DEL-BOM-CCU",
         "BLR, hyd ,Hyd, blr",
         "",
         "A"]
for t in tests:
    print(repr(t), "->", is_route_palindrome(t))

print("\nALL SET 3 TASKS COMPLETED!")
