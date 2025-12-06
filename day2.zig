const std = @import("std");

fn isInvalidId1(id: usize) bool {
    const num_digits = std.math.log10_int(id) + 1;

    if (@mod(num_digits, 2) != 0) return false;

    const first_half = id / std.math.pow(usize, 10, num_digits / 2);
    const second_half = @mod(id, std.math.pow(usize, 10, num_digits / 2));

    if (first_half == second_half) return true;
    return false;
}

fn sumInvalidIds(start: usize, end: usize, isInvalid: fn (usize) bool) usize {
    var sum: usize = 0;
    for (start..end) |id| {
        if (isInvalid(id)) sum += id;
    }
    return sum;
}

fn isInvalidId2(id: usize) bool {
    const num_digits = std.math.log10_int(id) + 1;

    var splits: usize = 2;
    split_loop: while (splits <= num_digits) : (splits += 1) {
        if (@mod(num_digits, splits) != 0) continue;

        const part_length = num_digits / splits;
        const first_part = id / std.math.pow(usize, 10, num_digits - part_length);

        for (1..splits) |i| {
            const part = @mod(id / std.math.pow(usize, 10, num_digits - (i + 1) * part_length), std.math.pow(usize, 10, part_length));
            if (part != first_part) continue :split_loop;
        }
        return true;
    }

    return false;
}

test "isInvalidId2 test" {
    try std.testing.expect(isInvalidId2(123123) == true);
    try std.testing.expect(isInvalidId2(121212) == true);
    try std.testing.expect(isInvalidId2(12121212121212) == true);
    try std.testing.expect(isInvalidId2(123456) == false);
    try std.testing.expect(isInvalidId2(1231234) == false);
    try std.testing.expect(isInvalidId2(11112222) == false);
    try std.testing.expect(isInvalidId2(1111111) == true);
}

pub fn main() !void {
    const input_file = try std.fs.cwd().openFile("inputs/day2.txt", .{ .mode = .read_only });
    defer input_file.close();

    var buffer: [1024]u8 = undefined;
    var file_reader: std.fs.File.Reader = input_file.reader(&buffer);
    const reader = &file_reader.interface;

    var part1_sum: usize = 0;
    var part2_sum: usize = 0;
    while (reader.takeDelimiterExclusive('-')) |first| {
        _ = try reader.takeByte();
        const second = try reader.takeDelimiterExclusive(',');
        _ = reader.takeByte() catch |err| switch (err) {
            error.EndOfStream => {},
            else => return err,
        };

        const first_int = try std.fmt.parseInt(usize, first, 10);
        const second_int = try std.fmt.parseInt(usize, second, 10);

        part1_sum += sumInvalidIds(first_int, second_int, isInvalidId1);
        part2_sum += sumInvalidIds(first_int, second_int, isInvalidId2);
    } else |err| switch (err) {
        error.EndOfStream => {},
        else => return err,
    }

    std.debug.print("part1 sum: {} part2 sum: {}\n", .{ part1_sum, part2_sum });
}
