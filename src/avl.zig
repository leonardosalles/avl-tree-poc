const std = @import("std");
const Allocator = std.mem.Allocator;

const Node = struct {
    key: i32,
    height: i32,
    left: ?*Node,
    right: ?*Node,
};

fn height(n: ?*Node) i32 {
    return if (n) |node| node.height else 0;
}

fn factor(n: *Node) i32 {
    return height(n.left) - height(n.right);
}

fn refreshHeight(n: *Node) void {
    n.height = 1 + @max(height(n.left), height(n.right));
}

fn rotateRight(y: *Node) *Node {
    const x = y.left.?;
    y.left = x.right;
    x.right = y;
    refreshHeight(y);
    refreshHeight(x);
    return x;
}

fn rotateLeft(x: *Node) *Node {
    const y = x.right.?;
    x.right = y.left;
    y.left = x;
    refreshHeight(x);
    refreshHeight(y);
    return y;
}

fn fix(n: *Node) *Node {
    refreshHeight(n);
    const bf = factor(n);

    if (bf > 1) {
        if (factor(n.left.?) < 0) n.left = rotateLeft(n.left.?);
        return rotateRight(n);
    }

    if (bf < -1) {
        if (factor(n.right.?) > 0) n.right = rotateRight(n.right.?);
        return rotateLeft(n);
    }

    return n;
}

fn make(allocator: Allocator, key: i32) !*Node {
    const n = try allocator.create(Node);
    n.* = .{ .key = key, .height = 1, .left = null, .right = null };
    return n;
}

fn put(allocator: Allocator, n: ?*Node, key: i32) !*Node {
    const node = n orelse return make(allocator, key);

    if (key < node.key) {
        node.left = try put(allocator, node.left, key);
    } else if (key > node.key) {
        node.right = try put(allocator, node.right, key);
    }

    return fix(node);
}

fn leftmost(n: *Node) *Node {
    var cur = n;
    while (cur.left) |left| cur = left;
    return cur;
}

fn del(allocator: Allocator, n: ?*Node, key: i32) ?*Node {
    const node = n orelse return null;

    if (key < node.key) {
        node.left = del(allocator, node.left, key);
    } else if (key > node.key) {
        node.right = del(allocator, node.right, key);
    } else {
        if (node.left == null or node.right == null) {
            const child = node.left orelse node.right;
            allocator.destroy(node);
            return child;
        }
        const next = leftmost(node.right.?);
        node.key = next.key;
        node.right = del(allocator, node.right, next.key);
    }

    return fix(node);
}

fn freeAll(allocator: Allocator, n: ?*Node) void {
    const node = n orelse return;
    freeAll(allocator, node.left);
    freeAll(allocator, node.right);
    allocator.destroy(node);
}

pub const Tree = struct {
    root: ?*Node,
    allocator: Allocator,

    pub fn init(allocator: Allocator) Tree {
        return .{ .root = null, .allocator = allocator };
    }

    pub fn deinit(self: *Tree) void {
        freeAll(self.allocator, self.root);
        self.root = null;
    }

    pub fn insert(self: *Tree, key: i32) !void {
        self.root = try put(self.allocator, self.root, key);
    }

    pub fn remove(self: *Tree, key: i32) void {
        self.root = del(self.allocator, self.root, key);
    }

    pub fn has(self: *const Tree, key: i32) bool {
        var cur = self.root;
        while (cur) |node| {
            if (key == node.key) return true;
            cur = if (key < node.key) node.left else node.right;
        }
        return false;
    }

    pub fn height(self: *const Tree) i32 {
        return if (self.root) |r| r.height else 0;
    }
};
