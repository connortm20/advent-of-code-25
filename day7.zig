const std = @import("std");

fn readInputFile(allocator: std.mem.Allocator, file_subpath: []const u8) ![]u8 {
    const input_file = try std.fs.cwd().openFile(file_subpath, .{ .mode = .read_only });
    defer input_file.close();

    var buffer: [1024]u8 = undefined;
    var file_reader: std.fs.File.Reader = input_file.reader(&buffer);
    const reader = &file_reader.interface;

    // const file_content = try reader.allocRemaining(allocator, std.Io.Limit.unlimited);
    const file_size = try input_file.getEndPos();
    return try reader.readAlloc(allocator, file_size);
}

fn parseInputSlices(allocator: std.mem.Allocator, file_content: []u8) ![]const []const u8 {
    var input_lines: std.ArrayList([]const u8) = .empty;
    defer input_lines.deinit(allocator);
    var i: usize = 0;
    while (true) {
        const start = i;
        while (i < file_content.len and file_content[i] != '\n') : (i += 1) {}
        var line = file_content[start..i];
        if (line.len > 0 and line[line.len - 1] == '\r') {
            line = line[0 .. line.len - 1];
        }
        try input_lines.append(allocator, line);
        if (i >= file_content.len) break;
        i += 1;
    }

    return try input_lines.toOwnedSlice(allocator);
}

fn findStart(input: []const []const u8) !usize {
    const top_line = input[0];
    for (top_line, 0..) |char, i| {
        if (char == 'S') return i;
    }
    return error.NoStartFound;
}

pub fn main() !void {
    var gpa = std.heap.DebugAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    const file_content = try readInputFile(allocator, "inputs/day7.txt");
    defer allocator.free(file_content);

    const input_slices = try parseInputSlices(allocator, file_content);
    defer allocator.free(input_slices);

    const start_pos = try findStart(input_slices);

    std.debug.print("Start position: {d}\n", .{start_pos});
}
