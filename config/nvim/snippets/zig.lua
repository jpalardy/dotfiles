return {
  { prefix = 'var',   body = 'var $0: usize = 0;' },
  { prefix = 'panic', body = 'std.debug.panic("{s}", .{$0});' },
}
