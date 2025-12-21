const std = @import("std");

pub fn readNum(input: []const []const u8, col: usize) ?usize {
    var num: ?usize = null;
    for (0..input.len) |i| {
        const next_char = input[i][col];
        if (next_char < '0' or next_char > '9') continue;

        const next_digit: usize = @intCast(next_char - '0');
        num = (num orelse 0) * 10 + next_digit;
    }

    return num;
}

test "readNum" {
    const input = [_][]const u8{
        "  1  ",
        " 23  ",
        "456  ",
    };

    try std.testing.expect(readNum(&input, 2) == 136);
    try std.testing.expect(readNum(&input, 1) == 25);
    try std.testing.expect(readNum(&input, 3) == null);
}

const OperandStack = struct {
    values: [8]usize,
    pos: usize,

    pub fn init() OperandStack {
        return OperandStack{
            .values = [_]usize{0} ** 8,
            .pos = 0,
        };
    }

    pub fn push(self: *OperandStack, value: usize) !void {
        // std.debug.print("current len: {}, pos: {}\n", .{ self.values.len, self.pos });
        if (self.pos >= self.values.len) return error.StackOverflow;

        // std.debug.print("Pushing value: {}\n", .{value});
        self.values[self.pos] = value;
        self.pos += 1;
    }

    pub fn pop(self: *OperandStack) !usize {
        if (self.pos == 0) return error.StackUnderflow;

        // std.debug.print("Popping value: {}\n", .{self.values[self.pos - 1]});
        self.pos -= 1;
        return self.values[self.pos];
    }
};

pub fn main() !void {
    const input_file = try std.fs.cwd().openFile("inputs/day6.txt", .{ .mode = .read_only });
    defer input_file.close();

    var buffer: [2048 * 2]u8 = undefined;
    var file_reader: std.fs.File.Reader = input_file.reader(&buffer);
    const reader = &file_reader.interface;

    const input_rows = 5;
    const input_cols = 3766;
    var input_array: [input_rows][input_cols]u8 = undefined;

    outer: for (0..input_rows) |i| {
        for (0..input_cols) |j| {
            input_array[i][j] = reader.takeByte() catch |err| {
                switch (err) {
                    error.EndOfStream => break :outer,
                    else => return err,
                }
            };
        }
        _ = try reader.takeByte(); // consume newline
    }

    var row_slices: [input_rows][]const u8 = undefined;
    for (0..input_rows) |i| {
        row_slices[i] = input_array[i][0..input_cols];
    }
    const input_slices: []const []const u8 = row_slices[0..];

    var current_total: usize = 0;
    var math_stack = OperandStack.init();

    var col: usize = input_cols - 1;
    while (true) {
        try math_stack.push(readNum(input_slices, col) orelse {
            col -= 1;
            continue;
        });

        if (input_slices[input_rows - 1][col] == '+') {
            var answer = try math_stack.pop();
            while (math_stack.pop()) |next_num| {
                std.debug.print("Adding: {}\n", .{next_num});
                answer += next_num;
            } else |err| {
                switch (err) {
                    error.StackUnderflow => {},
                    else => return err,
                }
            }
            current_total += answer;
            std.debug.print("Current total is now: {}\n", .{current_total});
        } else if (input_slices[input_rows - 1][col] == '*') {
            var answer = try math_stack.pop();
            while (math_stack.pop()) |next_num| {
                std.debug.print("Multiplying by: {}\n", .{next_num});
                answer *= next_num;
            } else |err| {
                switch (err) {
                    error.StackUnderflow => {},
                    else => return err,
                }
            }
            current_total += answer;
            std.debug.print("Current total is now: {}\n", .{current_total});
        }

        if (col == 0) break;
        col -= 1;
    }

    std.debug.print("Final total: {}\n", .{current_total});
}
