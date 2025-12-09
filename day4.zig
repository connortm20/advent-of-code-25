const std = @import("std");

fn isPaperRoll(row: isize, col: isize, map: []const []const u8) bool {
    if (row < 0 or col < 0) return false;

    const urow: usize = @intCast(row);
    const ucol: usize = @intCast(col);
    if (urow >= map.len) return false;
    if (ucol >= map[urow].len) return false;

    if (map[urow][ucol] == '@') return true;
    return false;
}

fn countTouchingRolls(row: isize, col: isize, map: []const []const u8) usize {
    var touching_rolls: usize = 0;
    var check_row: isize = row - 1;
    while (check_row <= row + 1) : (check_row += 1) {
        var check_col: isize = col - 1;
        while (check_col <= col + 1) : (check_col += 1) {
            if (check_row == row and check_col == col) continue;
            if (isPaperRoll(check_row, check_col, map)) touching_rolls += 1;
        }
    }
    return touching_rolls;
}

fn solvePart1(input: []const []const u8) usize {
    var sum: usize = 0;
    for (input, 0..) |line, row| {
        for (line, 0..) |_, col| {
            if (!isPaperRoll(@intCast(row), @intCast(col), input)) continue;
            if (countTouchingRolls(@intCast(row), @intCast(col), input) < 4) sum += 1;
        }
    }
    return sum;
}

test "part1 examples" {
    const example_input = [_][]const u8{
        "..@@.@@@@.",
        "@@@.@.@.@@",
        "@@@@@.@.@@",
        "@.@@@@..@.",
        "@@.@@@@.@@",
        ".@@@@@@@.@",
        ".@.@.@.@@@",
        "@.@@@.@@@@",
        ".@@@@@@@@.",
        "@.@.@@@.@.",
    };
    try std.testing.expect(solvePart1(&example_input) == 13);
}

fn countAndRemoveRolls(comptime size: usize, input: []const []const u8, buffer: *[size][size]u8) usize {
    var sum: usize = 0;
    for (input, 0..) |line, row| {
        for (line, 0..) |_, col| {
            if (!isPaperRoll(@intCast(row), @intCast(col), input)) {
                buffer[row][col] = line[col];
                continue;
            }
            if (countTouchingRolls(@intCast(row), @intCast(col), input) < 4) {
                sum += 1;
                buffer[row][col] = '.';
            } else {
                buffer[row][col] = line[col];
            }
        }
    }
    return sum;
}

fn solvePart2(comptime size: usize, input: []const []const u8) usize {
    var buffer: [size][size]u8 = undefined;
    var removed_roles = countAndRemoveRolls(size, input, &buffer);

    var sum: usize = 0;
    while (removed_roles > 0) {
        sum += removed_roles;

        var buffer_slices: [size][]const u8 = undefined;
        for (&buffer_slices, 0..) |*slice, i| {
            slice.* = buffer[i][0..];
        }
        removed_roles = countAndRemoveRolls(size, &buffer_slices, &buffer);
    }
    return sum;
}

test "part2 examples" {
    const example_input = [_][]const u8{
        "..@@.@@@@.",
        "@@@.@.@.@@",
        "@@@@@.@.@@",
        "@.@@@@..@.",
        "@@.@@@@.@@",
        ".@@@@@@@.@",
        ".@.@.@.@@@",
        "@.@@@.@@@@",
        ".@@@@@@@@.",
        "@.@.@@@.@.",
    };
    try std.testing.expect(solvePart2(10, &example_input) == 43);
}

fn trim(s: []const u8) []const u8 { // need this for windows newlines :(
    var start: usize = 0;
    var end: usize = s.len;

    while (start < end and std.ascii.isWhitespace(s[start])) : (start += 1) {}
    while (end > start and std.ascii.isWhitespace(s[end - 1])) : (end -= 1) {}

    return s[start..end];
}

pub fn main() !void {
    const input_file = try std.fs.cwd().openFile("inputs/day4.txt", .{ .mode = .read_only });
    defer input_file.close();

    var buffer: [1024]u8 = undefined;
    var file_reader: std.fs.File.Reader = input_file.reader(&buffer);
    const reader = &file_reader.interface;

    var full_input: [138][138]u8 = undefined;
    var row_idx: usize = 0;
    while (reader.takeDelimiterInclusive('\n')) |line| {
        const trimmed_line = trim(line);
        @memcpy(full_input[row_idx][0..trimmed_line.len], trimmed_line);
        row_idx += 1;
    } else |err| switch (err) {
        error.EndOfStream => {},
        else => return err,
    }
    var row_slices: [138][]const u8 = undefined;
    for (&row_slices, 0..) |*row_slice, i| {
        row_slice.* = full_input[i][0..row_idx];
    }
    const result = solvePart1(&row_slices);
    std.debug.print("Part 1: {}\n", .{result});

    const result2 = solvePart2(138, &row_slices);
    std.debug.print("Part 2: {}\n", .{result2});
}
