const std = @import("std");
const Io = std.Io;

const avl = @import("avl.zig");

pub fn main(init: std.process.Init) !void {
    const io = init.io;

    var stdout_buffer: [4096]u8 = undefined;
    var stdout_file_writer: Io.File.Writer = .init(.stdout(), io, &stdout_buffer);
    const out = &stdout_file_writer.interface;

    var gpa: std.heap.DebugAllocator(.{}) = .init;
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    var tree = avl.Tree.init(allocator);
    defer tree.deinit();

    const numbers = [_]i32{ 30, 10, 50, 5, 20, 40, 60, 1, 7 };

    try out.print("Inserting: ", .{});
    for (numbers) |n| {
        try tree.insert(n);
        try out.print("{d} ", .{n});
    }
    try out.print("\n", .{});

    try out.print("Root height: {d}\n", .{tree.height()});

    const buscas = [_]i32{ 10, 40, 99 };
    for (buscas) |n| {
        try out.print("Tree has {d}? {s}\n", .{ n, if (tree.has(n)) "yes" else "no" });
    }

    try out.print("\nRemoving 10 e 50...\n", .{});
    tree.remove(10);
    tree.remove(50);

    try out.print("Tree has 10? {s}\n", .{if (tree.has(10)) "sim" else "nao"});
    try out.print("Tree has 50? {s}\n", .{if (tree.has(50)) "sim" else "nao"});
    try out.print("Tree has 30? {s}\n", .{if (tree.has(30)) "sim" else "nao"});
    try out.print("Tree height: {d}\n", .{tree.height()});

    try stdout_file_writer.flush();
}
