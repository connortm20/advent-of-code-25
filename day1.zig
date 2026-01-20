const std = @import("std");

const print = std.debug.print;
const testing = std.testing;

fn trim(s: []const u8) []const u8 {
    var start: usize = 0;
    var end: usize = s.len;

    while (start < end and std.ascii.isWhitespace(s[start])) : (start += 1) {}
    while (end > start and std.ascii.isWhitespace(s[end - 1])) : (end -= 1) {}

    return s[start..end];
}

fn addLineToList(allocator: std.mem.Allocator, line: []const u8, input_list: *std.ArrayList([]u8)) !void {
    const trimmed_line = trim(line);
    const buf = try allocator.alloc(u8, trimmed_line.len);
    @memcpy(buf, trimmed_line);

    try input_list.append(allocator, buf);
}

fn readInput(allocator: std.mem.Allocator, path: []const u8) !std.ArrayList([]u8) {
    const input_file = try std.fs.cwd().openFile(path, .{ .mode = .read_only });
    defer input_file.close();

    var buffer: [1024]u8 = undefined;
    var file_reader: std.fs.File.Reader = input_file.reader(&buffer);
    const reader = &file_reader.interface;

    var input_list: std.ArrayList([]u8) = .empty;

    while (reader.takeDelimiterInclusive('\n')) |line| {
        try addLineToList(allocator, line, &input_list);
    } else |err| switch (err) {
        error.EndOfStream => {
            const line = try reader.take(reader.end - reader.seek);
            try addLineToList(allocator, line, &input_list);
        },
        else => return err,
    }
    return input_list;
}

fn pointedAtZero(input_list: std.ArrayList([]u8)) !isize {
    var dial_position: isize = 50;
    var point_at_zero: isize = 0;
    for (input_list.items) |item| {
        const direction: isize = if (item[0] == 'R') 1 else -1;
        const distance = try std.fmt.parseInt(isize, item[1..], 10);
        const true_distance: isize = distance * direction;

        const new_dial = dial_position + true_distance;
        if (new_dial > 99 or new_dial < 0) {
            dial_position = @mod(new_dial, 100);
        } else {
            dial_position = new_dial;
        }
        if (dial_position == 0) {
            point_at_zero += 1;
        }
    }
    return point_at_zero;
}

const Day1Error = error{
    InvalidCrossingCount,
};

fn countZeroCrosses(input_list: std.ArrayList([]u8)) !isize {
    var position: isize = 50;
    var count: isize = 0;
    for (input_list.items) |item| {
        const direction: isize = if (item[0] == 'R') 1 else -1;
        const distance = try std.fmt.parseInt(isize, item[1..], 10);
        const true_distance: isize = distance * direction;
        const new_pos = position + true_distance;
        print("Item: {s} dial_postion: {d}\n", .{ item, position });

        const crosses: isize = @intCast(@abs(@divFloor(new_pos, 100)) - @abs(@divFloor(position, 100)));
        count += crosses;
        if (position == 0 and direction == -1) {
            count -= 1;
        }

        position = @mod(new_pos, 100);

        if (crosses == 0 and position == 0) count += 1;

        print("New dial position: {d}, crossed zero: {d}\n", .{ position, count });
    }
    return count;
}

test "countZeroCrosses zero loops" {
    const allocator = testing.allocator;

    var input_list: std.ArrayList([]u8) = .empty;
    defer {
        for (input_list.items) |s| {
            allocator.free(s);
        }
        input_list.deinit(allocator);
    }

    try addLineToList(allocator, "R50", &input_list);
    try addLineToList(allocator, "R200", &input_list);

    const crosses = try countZeroCrosses(input_list);
    try testing.expect(crosses == 3);
}

test "countZeroCrosses start at 0  move L99" {
    const allocator = testing.allocator;

    var input_list: std.ArrayList([]u8) = .empty;
    defer {
        for (input_list.items) |s| {
            allocator.free(s);
        }
        input_list.deinit(allocator);
    }

    try addLineToList(allocator, "R50", &input_list);
    try addLineToList(allocator, "L99", &input_list);

    const crosses = try countZeroCrosses(input_list);
    try testing.expect(crosses == 1);
}

test "countZeroCrosses start at 0 move R99" {
    const allocator = testing.allocator;

    var input_list: std.ArrayList([]u8) = .empty;
    defer {
        for (input_list.items) |s| {
            allocator.free(s);
        }
        input_list.deinit(allocator);
    }

    try addLineToList(allocator, "R50", &input_list);
    try addLineToList(allocator, "R99", &input_list);

    const crosses = try countZeroCrosses(input_list);
    try testing.expect(crosses == 1);
}

test "countZeroCrosses non mod" {
    const allocator = testing.allocator;

    var input_list: std.ArrayList([]u8) = .empty;
    defer {
        for (input_list.items) |s| {
            allocator.free(s);
        }
        input_list.deinit(allocator);
    }

    try addLineToList(allocator, "L49", &input_list);
    try addLineToList(allocator, "L1", &input_list);
    try addLineToList(allocator, "R1", &input_list);
    try addLineToList(allocator, "L1", &input_list);

    const points = try countZeroCrosses(input_list);
    try testing.expect(points == 2);
}

test "countZeroCrosses provided example" {
    const allocator = testing.allocator;

    var input_list: std.ArrayList([]u8) = .empty;
    defer {
        for (input_list.items) |s| {
            allocator.free(s);
        }
        input_list.deinit(allocator);
    }

    try addLineToList(allocator, "L68", &input_list);
    try addLineToList(allocator, "L30", &input_list);
    try addLineToList(allocator, "R48", &input_list);
    try addLineToList(allocator, "L5", &input_list);
    try addLineToList(allocator, "R60", &input_list);
    try addLineToList(allocator, "L55", &input_list);
    try addLineToList(allocator, "L1", &input_list);
    try addLineToList(allocator, "L99", &input_list);
    try addLineToList(allocator, "R14", &input_list);
    try addLineToList(allocator, "L82", &input_list);

    const points = try countZeroCrosses(input_list);
    try testing.expect(points == 6);
}

pub fn main() !void {
    var gpa = std.heap.DebugAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    var input_list = try readInput(allocator, "inputs/day1.txt");
    defer {
        for (input_list.items) |s| {
            allocator.free(s);
        }
        input_list.deinit(allocator);
    }

    const crossed_zero = try countZeroCrosses(input_list);
    const point_at_zero = try pointedAtZero(input_list);

    print("Crossed zero: {d}, Pointed at zero: {d}\n", .{ crossed_zero, point_at_zero });
}
