const std = @import("std");

const Range = struct {
    start: usize,
    end: usize,
};

fn rangeLessThan(_: void, lhs: Range, rhs: Range) bool {
    return lhs.start < rhs.start;
}

fn mergeRanges(ranges: *std.ArrayList(Range)) void {
    std.mem.sort(Range, ranges.items, {}, rangeLessThan);

    var i: usize = 0;
    while (i < ranges.items.len) : (i += 1) {
        var cur_range = &ranges.items[i];
        const next_i = i + 1;
        while (next_i < ranges.items.len) {
            const next_range = ranges.items[i + 1];
            if (next_range.start <= cur_range.end) {
                if (next_range.end > cur_range.end) {
                    cur_range.end = next_range.end;
                }
                _ = ranges.orderedRemove(i + 1);
            } else break;
        }
    }
}

test "mergeRanges" {
    const allocator = std.testing.allocator;
    var ranges: std.ArrayList(Range) = .empty;
    defer ranges.deinit(allocator);

    try ranges.append(allocator, Range{ .start = 8, .end = 12 });
    try ranges.append(allocator, Range{ .start = 5, .end = 10 });
    try ranges.append(allocator, Range{ .start = 18, .end = 25 });
    try ranges.append(allocator, Range{ .start = 30, .end = 35 });
    try ranges.append(allocator, Range{ .start = 15, .end = 20 });

    mergeRanges(&ranges);

    try std.testing.expect(ranges.items.len == 3);
    try std.testing.expect(ranges.items[0].start == 5 and ranges.items[0].end == 12);
    try std.testing.expect(ranges.items[1].start == 15 and ranges.items[1].end == 25);
    try std.testing.expect(ranges.items[2].start == 30 and ranges.items[2].end == 35);
}

fn solvePart1(range_input: *std.ArrayList(Range), check_ids: *std.ArrayList(usize)) usize {
    mergeRanges(range_input);

    var count: usize = 0;
    for (check_ids.items) |id| {
        var found = false;
        for (range_input.items) |r| {
            if (id >= r.start and id <= r.end) {
                found = true;
                break;
            }
        }
        if (found) {
            count += 1;
        }
    }
    return count;
}

test "solvePart1 provided" {
    const allocator = std.testing.allocator;
    var ranges: std.ArrayList(Range) = .empty;
    defer ranges.deinit(allocator);

    try ranges.append(allocator, Range{ .start = 3, .end = 5 });
    try ranges.append(allocator, Range{ .start = 10, .end = 14 });
    try ranges.append(allocator, Range{ .start = 16, .end = 20 });
    try ranges.append(allocator, Range{ .start = 12, .end = 18 });

    var check_ids: std.ArrayList(usize) = .empty;
    defer check_ids.deinit(allocator);

    try check_ids.append(allocator, 1);
    try check_ids.append(allocator, 5);
    try check_ids.append(allocator, 8);
    try check_ids.append(allocator, 11);
    try check_ids.append(allocator, 17);
    try check_ids.append(allocator, 32);

    const count = solvePart1(&ranges, &check_ids);
    try std.testing.expect(count == 3);
}

test "solvePart1 edgecases" {
    const allocator = std.testing.allocator;
    var ranges: std.ArrayList(Range) = .empty;
    defer ranges.deinit(allocator);

    try ranges.append(allocator, Range{ .start = 0, .end = 99 });
    try ranges.append(allocator, Range{ .start = 100, .end = 200 });
    try ranges.append(allocator, Range{ .start = 202, .end = 249 });

    var check_ids: std.ArrayList(usize) = .empty;
    defer check_ids.deinit(allocator);

    try check_ids.append(allocator, 0);
    try check_ids.append(allocator, 99);
    try check_ids.append(allocator, 100);
    try check_ids.append(allocator, 200);

    try check_ids.append(allocator, 201);
    try check_ids.append(allocator, 250);

    const count = solvePart1(&ranges, &check_ids);
    try std.testing.expect(count == 4);
}

fn solvePart2(range_input: *std.ArrayList(Range)) usize {
    var sum: usize = 0;
    for (range_input.items) |range| {
        sum += (range.end - range.start + 1);
    }
    return sum;
}

fn trim(s: []const u8) []const u8 { // need this for windows newlines :(
    var start: usize = 0;
    var end: usize = s.len;

    while (start < end and std.ascii.isWhitespace(s[start])) : (start += 1) {}
    while (end > start and std.ascii.isWhitespace(s[end - 1])) : (end -= 1) {}

    return s[start..end];
}

fn parseRange(input: []const u8) !Range {
    const dash_index = std.mem.indexOf(u8, input, "-");
    if (dash_index == null) {
        return error.InvalidRangeFormat;
    }
    const dash_pos = dash_index.?;
    const start_str = trim(input[0..dash_pos]);
    const end_str = trim(input[dash_pos + 1 ..]);

    const start = try std.fmt.parseUnsigned(usize, start_str, 10);
    const end = try std.fmt.parseUnsigned(usize, end_str, 10);

    if (start > end) {
        return error.InvalidRangeValues;
    }

    return Range{ .start = start, .end = end };
}

pub fn main() !void {
    const input_file = try std.fs.cwd().openFile("inputs/day5.txt", .{ .mode = .read_only });
    defer input_file.close();

    var buffer: [1024]u8 = undefined;
    var file_reader: std.fs.File.Reader = input_file.reader(&buffer);
    const reader = &file_reader.interface;

    var gpa = std.heap.DebugAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    var ranges: std.ArrayList(Range) = .empty;
    defer ranges.deinit(allocator);

    while (reader.takeDelimiterInclusive('\n')) |line| {
        const trimmed_line = trim(line);
        if (trimmed_line.len == 0) break;

        const range = try parseRange(trimmed_line);

        try ranges.append(allocator, range);
    } else |err| switch (err) {
        else => return err,
    }

    var check_ids: std.ArrayList(usize) = .empty;
    defer check_ids.deinit(allocator);

    while (reader.takeDelimiterInclusive('\n')) |id| {
        const id_int = try std.fmt.parseInt(usize, trim(id), 10);
        try check_ids.append(allocator, id_int);
    } else |err| switch (err) {
        error.EndOfStream => {},
        else => return err,
    }

    const count_valid = solvePart1(&ranges, &check_ids);
    std.debug.print("Part 1: {d}\n", .{count_valid});
    const total_covered = solvePart2(&ranges);
    std.debug.print("Part 2: {d}\n", .{total_covered});
}
