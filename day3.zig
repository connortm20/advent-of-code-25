const std = @import("std");
fn maxCharIndex(input: []const u8) usize {
    var max_i: usize = 0;
    for (input, 0..) |char, i| {
        if (char > input[max_i]) max_i = i;
    }
    return max_i;
}

fn maxChar(input: []const u8) u8 {
    const max_i = maxCharIndex(input);
    return input[max_i];
}

fn maxJolt(input: []const u8) !usize {
    var max_so_far: usize = 0;
    for (0..input.len - 1) |i| {
        const second_char = maxChar(input[i + 1 ..]);
        const this_max = try std.fmt.parseInt(usize, &[_]u8{ input[i], second_char }, 10);
        if (this_max > max_so_far) max_so_far = this_max;
    }
    return max_so_far;
}

test "maxJolt base inputs" {
    try std.testing.expect(try maxJolt("987654321111111") == 98);
    try std.testing.expect(try maxJolt("811111111111119") == 89);
    try std.testing.expect(try maxJolt("234234234234278") == 78);
    try std.testing.expect(try maxJolt("818181911112111") == 92);
}

fn maxJolt2(input: []const u8, num_chars: usize, buf: []u8) []const u8 {
    if (num_chars == 0) return buf;

    const upper_bound = input.len - num_chars + 1;
    const max_i = maxCharIndex(input[0..upper_bound]);

    const buf_pos = buf.len - num_chars;
    buf[buf_pos] = input[max_i];

    return maxJolt2(input[max_i + 1 ..], num_chars - 1, buf);
}

test "maxJolt2 len2 inputs" {
    const out_len = 2;
    var out: [out_len]u8 = undefined;
    try std.testing.expect(std.mem.eql(u8, maxJolt2("987654321111111", out_len, &out), "98"));
    try std.testing.expect(std.mem.eql(u8, maxJolt2("811111111111119", out_len, &out), "89"));
    try std.testing.expect(std.mem.eql(u8, maxJolt2("234234234234278", out_len, &out), "78"));
    try std.testing.expect(std.mem.eql(u8, maxJolt2("818181911112111", out_len, &out), "92"));
}

test "maxJolt2 len12 inputs" {
    const out_len = 12;
    var out: [out_len]u8 = undefined;
    try std.testing.expect(std.mem.eql(u8, maxJolt2("987654321111111", out_len, &out), "987654321111"));
    try std.testing.expect(std.mem.eql(u8, maxJolt2("811111111111119", out_len, &out), "811111111119"));
    try std.testing.expect(std.mem.eql(u8, maxJolt2("234234234234278", out_len, &out), "434234234278"));
    try std.testing.expect(std.mem.eql(u8, maxJolt2("818181911112111", out_len, &out), "888911112111"));
}

fn trim(s: []const u8) []const u8 { // need this for windows newlines :(
    var start: usize = 0;
    var end: usize = s.len;

    while (start < end and std.ascii.isWhitespace(s[start])) : (start += 1) {}
    while (end > start and std.ascii.isWhitespace(s[end - 1])) : (end -= 1) {}

    return s[start..end];
}

pub fn main() !void {
    const input_file = try std.fs.cwd().openFile("inputs/day3.txt", .{ .mode = .read_only });
    defer input_file.close();

    var buffer: [1024]u8 = undefined;
    var file_reader: std.fs.File.Reader = input_file.reader(&buffer);
    const reader = &file_reader.interface;

    const out_len = 12;
    var jolt_buf: [out_len]u8 = undefined;
    var jolt_sum: usize = 0;
    while (reader.takeDelimiterInclusive('\n')) |line| {
        const trimmed_line = trim(line);
        const out = maxJolt2(trimmed_line, out_len, &jolt_buf);
        jolt_sum += try std.fmt.parseInt(usize, out, 10);
    } else |err| switch (err) {
        error.EndOfStream => {},
        else => return err,
    }
    std.debug.print("Total jolt sum with length {d}: {d}\n", .{ out_len, jolt_sum });
}
