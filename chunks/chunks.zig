const std = @import("std");

fn generate(allocator: std.mem.Allocator) ![]u8 {
    // var letters = try std.ArrayList(u8).initCapacity(allocator, 26);
    var letters: std.ArrayList(u8) = .empty;
    defer letters.deinit(allocator); // not (strictly) needed because of toOwnedSlice

    for ('a'..'z' + 1) |c| {
        try letters.append(allocator, @intCast(c));
    }
    return letters.toOwnedSlice(allocator);
}

pub fn main(init: std.process.Init) !void {
    var arena = std.heap.ArenaAllocator.init(std.heap.page_allocator);
    defer arena.deinit();

    var buffer: [256]u8 = undefined;
    var fba = std.heap.FixedBufferAllocator.init(&buffer);

    const allocators = [_]std.mem.Allocator{
        init.gpa,
        init.arena.allocator(),
        arena.allocator(),
        fba.allocator(),
    };

    for (allocators) |allocator| {
        const res = try generate(allocator);
        defer allocator.free(res);
        std.debug.print("res = {s}\n", .{res});
    }

    // var hash = std.AutoHashMap(usize, xxx).init(allocator);
    // defer hash.deinit();
}
