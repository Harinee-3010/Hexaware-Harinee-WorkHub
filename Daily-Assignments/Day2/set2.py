from collections import deque

print("\nTASK 1: BST OF CLAIM IDS")

class Node:
    def __init__(self, key):
        self.key = key
        self.left = None
        self.right = None

class ClaimBST:
    def __init__(self):
        self.root = None

    def insert(self, key):
        if self.root is None:
            self.root = Node(key)
            return True
        cur = self.root
        while True:
            if key == cur.key:
                return False          # duplicate claim ID rejected
            if key < cur.key:
                if cur.left is None:
                    cur.left = Node(key)
                    return True
                cur = cur.left
            else:
                if cur.right is None:
                    cur.right = Node(key)
                    return True
                cur = cur.right

    def search(self, key):
        cur = self.root
        while cur:
            if key == cur.key:
                return True
            cur = cur.left if key < cur.key else cur.right
        return False

def inorder(n, out):
    if n:
        inorder(n.left, out)
        out.append(n.key)
        inorder(n.right, out)
    return out

def preorder(n, out):
    if n:
        out.append(n.key)
        preorder(n.left, out)
        preorder(n.right, out)
    return out

def postorder(n, out):
    if n:
        postorder(n.left, out)
        postorder(n.right, out)
        out.append(n.key)
    return out

bst = ClaimBST()
for cid in [5050, 3020, 7080, 2010, 4030, 6060, 8090, 3550, 7500]:
    bst.insert(cid)

print("Inorder   :", inorder(bst.root, []))
print("Preorder  :", preorder(bst.root, []))
print("Postorder :", postorder(bst.root, []))
print("Search 4030:", bst.search(4030))
print("Search 9999:", bst.search(9999))
print("Insert duplicate 5050:", bst.insert(5050))
print("Inorder gives claims in sorted order (left < root < right)")

empty = ClaimBST()
print("Empty tree inorder :", inorder(empty.root, []))
print("Empty tree search  :", empty.search(1))

# TASK 2: HASHING TO DETECT DUPLICATE CLAIMS
print("\nTASK 2: DUPLICATE CLAIM DETECTION")

def normalise(policy, incident_date):
    policy = "".join(policy.split()).upper()
    return (policy, incident_date.strip())

def find_duplicates(claims):
    seen = {}                      # Python dict: open addressing handles collisions
    duplicates = []
    for claim_id, policy, date in claims:
        key = normalise(policy, date)
        if key in seen:
            duplicates.append((claim_id, "duplicate of", seen[key]))
        else:
            seen[key] = claim_id
    return duplicates

claims = [
    (1, "pol-1001", "2026-11-05"),
    (2, "POL-1001", "2026-11-05"),
    (3, "POL - 2002", "2026-11-06"),
    (4, "pol-2002", "2026-11-06"),
    (5, "POL-3003", "2026-11-07"),
    (6, "POL-1001", "2026-11-09"),
    (7, " Pol-3003 ", "2026-11-07"),
]
for d in find_duplicates(claims):
    print(d)
print("Total duplicates:", len(find_duplicates(claims)))
print("Empty input     :", find_duplicates([]))
print("No duplicates   :", find_duplicates([(1, "A1", "d1"), (2, "A2", "d1")]))

# Collision handling by separate chaining
class ChainedSet:
    def __init__(self, size=5):
        self.size = size
        self.buckets = [[] for _ in range(size)]

    def _hash(self, key):
        h = 0
        for ch in str(key):
            h = (h * 31 + ord(ch)) % self.size
        return h

    def add(self, key):
        bucket = self.buckets[self._hash(key)]
        if key in bucket:
            return False
        bucket.append(key)
        return True

cs = ChainedSet(3)
for key in [normalise(p, d) for _, p, d in claims]:
    cs.add(key)
print("Chained buckets (colliding keys share a bucket):")
for i, b in enumerate(cs.buckets):
    print("  Bucket", i, "->", b)

# TASK 3: CLAIM APPROVAL STAGES AS A DIRECTED GRAPH
print("\nTASK 3: APPROVAL STAGES GRAPH")

stages = {
    "registration": ["assessment"],
    "assessment": ["surveyor", "settlement"],
    "surveyor": ["settlement", "assessment"],
    "settlement": [],
}

def bfs_shortest_path(graph, src, dst):
    if src not in graph or dst not in graph:
        return None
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

def dfs_find_loop(graph):
    WHITE, GRAY, BLACK = 0, 1, 2
    colour = {u: WHITE for u in graph}
    stack_path = []
    def visit(u):
        colour[u] = GRAY
        stack_path.append(u)
        for v in graph[u]:
            if colour[v] == GRAY:
                return stack_path[stack_path.index(v):] + [v]
            if colour[v] == WHITE:
                found = visit(v)
                if found:
                    return found
        colour[u] = BLACK
        stack_path.pop()
        return None
    for u in graph:
        if colour[u] == WHITE:
            found = visit(u)
            if found:
                return found
    return None

print("Adjacency list:", stages)
print("Shortest path registration -> settlement:",
      bfs_shortest_path(stages, "registration", "settlement"))
print("Shortest path registration -> surveyor  :",
      bfs_shortest_path(stages, "registration", "surveyor"))
print("Shortest path settlement -> registration:",
      bfs_shortest_path(stages, "settlement", "registration"))
print("Loop detected by DFS:", dfs_find_loop(stages))
print("Loop in acyclic graph:",
      dfs_find_loop({"a": ["b"], "b": ["c"], "c": []}))
print("Empty graph          :", dfs_find_loop({}))

# TASK 4: LONGEST RUN OF DAYS WITH CLAIMS ABOVE 100
print("\nTASK 4: LONGEST RUN OF DAYS ABOVE 100 CLAIMS")

def longest_spike(claims_per_day, threshold=100):
    left = 0
    best_len, best_start = 0, -1
    for right in range(len(claims_per_day)):
        if claims_per_day[right] <= threshold:
            left = right + 1               # shrink window past the failing day
        elif right - left + 1 > best_len:
            best_len = right - left + 1
            best_start = left
    return best_start, best_len

daily = [80, 120, 130, 90, 101, 150, 160, 170, 99, 110, 105, 95, 140, 100]
start, length = longest_spike(daily)
print("Daily claims:", daily)
print("Longest run: starts on day", start, "length", length)
print("Values      :", daily[start:start + length])
print("Empty input :", longest_spike([]))
print("All below   :", longest_spike([10, 20, 30]))
print("All above   :", longest_spike([200, 300, 400]))

# TASK 5: MERGE TWO SORTED CLAIM LISTS USING TWO POINTERS
print("\nTASK 5: MERGE SORTED LISTS")

def merge_sorted(a, b):
    i = j = 0
    merged = []
    while i < len(a) and j < len(b):
        if a[i] <= b[j]:
            merged.append(a[i])
            i += 1
        else:
            merged.append(b[j])
            j += 1
    merged.extend(a[i:])
    merged.extend(b[j:])
    return merged

chennai = [1001, 1005, 1009, 1015, 1020]
mumbai = [1002, 1005, 1010, 1018]
print("Chennai office:", chennai)
print("Mumbai office :", mumbai)
print("Merged        :", merge_sorted(chennai, mumbai))
print("Left empty    :", merge_sorted([], mumbai))
print("Both empty    :", merge_sorted([], []))
print("Duplicates    :", merge_sorted([1, 1, 2], [1, 2, 2]))
print("Matches sorted():", merge_sorted(chennai, mumbai) == sorted(chennai + mumbai))

print("\nALL SET 2 TASKS COMPLETED!")
