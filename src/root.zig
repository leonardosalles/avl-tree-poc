const std = @import("std");

pub const Tree = @import("avl.zig").Tree;

test "insert and find" {
    var tree = Tree.init(std.testing.allocator);
    defer tree.deinit();

    try tree.insert(10);
    try tree.insert(20);
    try tree.insert(5);

    try std.testing.expect(tree.has(10));
    try std.testing.expect(tree.has(20));
    try std.testing.expect(tree.has(5));
    try std.testing.expect(!tree.has(99));
}

test "remove element" {
    var tree = Tree.init(std.testing.allocator);
    defer tree.deinit();

    try tree.insert(10);
    try tree.insert(20);
    try tree.insert(5);

    tree.remove(20);

    try std.testing.expect(tree.has(10));
    try std.testing.expect(!tree.has(20));
    try std.testing.expect(tree.has(5));
}

test "duplicates are ignored" {
    var tree = Tree.init(std.testing.allocator);
    defer tree.deinit();

    try tree.insert(7);
    try tree.insert(7);
    try tree.insert(7);

    try std.testing.expect(tree.has(7));
    try std.testing.expectEqual(@as(i32, 1), tree.height());
}

test "tree remains balanced" {
    var tree = Tree.init(std.testing.allocator);
    defer tree.deinit();

    for (0..15) |i| {
        try tree.insert(@intCast(i));
    }

    // AVL height is logarithmic; for 15 nodes, height should be <= 5
    try std.testing.expect(tree.height() <= 5);
}

test "remove root" {
    var tree = Tree.init(std.testing.allocator);
    defer tree.deinit();

    try tree.insert(10);
    tree.remove(10);

    try std.testing.expect(!tree.has(10));
    try std.testing.expectEqual(@as(i32, 0), tree.height());
}

test "removing non-existent element does not crash" {
    var tree = Tree.init(std.testing.allocator);
    defer tree.deinit();

    try tree.insert(1);
    tree.remove(999);

    try std.testing.expect(tree.has(1));
}

test "empty tree" {
    var tree = Tree.init(std.testing.allocator);
    defer tree.deinit();

    try std.testing.expect(!tree.has(0));
    try std.testing.expectEqual(@as(i32, 0), tree.height());
}
