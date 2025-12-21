const std = @import("std");

const CharType = enum {
    Whitespace,
    Newline,
    Digit,
    Operator,
};

fn classifyChar(c: u8) CharType {
    switch (c) {
        ' ', '\t' => return CharType.Whitespace,
        '\n', '\r' => return CharType.Newline,
        '0'...'9' => return CharType.Digit,
        '+', '*' => return CharType.Operator,
        else => return CharType.Whitespace,
    }
}

fn takeNextInt(reader: *std.Io.Reader) !usize {
    var num: usize = 0;

    while (reader.peekByte()) |next_byte| {
        const next_char_type = classifyChar(next_byte);
        switch (next_char_type) {
            .Digit => {
                const next_digit: usize = @intCast(try reader.takeByte() - '0');
                num = num * 10 + next_digit;
            },
            else => {
                return num;
            },
        }
    } else |err| switch (err) {
        error.EndOfStream => {
            return num;
        },
        else => return err,
    }
}

fn combineStack(stacks: *std.ArrayList(*std.ArrayList(usize)), operator: u8, n: usize) !usize {
    var total: usize = stacks.*.items[0].*.items[n];
    for (1..stacks.*.items.len - 1) |i| {
        const num = stacks.*.items[i].*.items[n];

        switch (operator) {
            '*' => total *= num,
            '+' => total += num,
            else => return error.InvalidInput,
        }
    }
    return total;
}

pub fn main() !void {
    const input_file = try std.fs.cwd().openFile("inputs/day6.txt", .{ .mode = .read_only });
    defer input_file.close();

    var buffer: [1024]u8 = undefined;
    var file_reader: std.fs.File.Reader = input_file.reader(&buffer);
    const reader = &file_reader.interface;

    var gpa = std.heap.DebugAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    var line_stacks: std.ArrayList(*std.ArrayList(usize)) = .empty;
    defer {
        for (line_stacks.items) |stack_ptr| {
            stack_ptr.*.deinit(allocator);
            allocator.destroy(stack_ptr);
        }
        line_stacks.deinit(allocator);
    }

    next_line: while (true) {
        const current_line = try allocator.create(std.ArrayList(usize));
        current_line.* = .empty;
        try line_stacks.append(allocator, current_line);

        while (reader.peekByte()) |next_byte| {
            const next_char_type = classifyChar(next_byte);
            switch (next_char_type) {
                .Newline => {
                    _ = try reader.takeByte();
                    continue :next_line;
                },
                .Whitespace => {
                    _ = try reader.takeByte();
                },
                .Digit => {
                    const next_int = try takeNextInt(reader);
                    try current_line.*.append(allocator, next_int);
                },
                .Operator => {
                    break :next_line;
                },
            }
        } else |err| switch (err) {
            error.EndOfStream => {},
            else => return err,
        }
    }

    var total: usize = 0;
    var operator_count: usize = 0;
    while (reader.takeByte()) |next_byte| {
        const next_char_type = classifyChar(next_byte);
        switch (next_char_type) {
            .Whitespace => continue,
            .Operator => {
                total += try combineStack(&line_stacks, next_byte, operator_count);
                operator_count += 1;
            },
            else => return error.InvalidInput,
        }
    } else |err| switch (err) {
        error.EndOfStream => {},
        else => return,
    }

    std.debug.print("Total: {d}\n", .{total});
}
