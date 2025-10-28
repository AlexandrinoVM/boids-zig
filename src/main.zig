const std = @import("std");
const rl = @import("raylib");

const boid = @import("boids.zig");

pub fn main() !void {
    rl.initWindow(1280,720,"window");
    rl.setTargetFPS(60);
    const allocator = std.heap.page_allocator;
    const numBoids:usize = 1000;
    var b = try std.ArrayList(boid.Boids).initCapacity(allocator,numBoids);
    var g = std.Random.DefaultPrng.init(blk:{
        const seed:u64 = @intCast(std.time.timestamp());
        break: blk seed;
    });
    const random = g.random();


for(0..1000) |_|{
    const valx = random.intRangeAtMost(i32, 0, rl.getScreenWidth());
    const valy = random.intRangeAtMost(i32, 0, rl.getScreenHeight());
    const positions = rl.Vector2{.x=@floatFromInt(valx),.y=@floatFromInt(valy)};
    try b.append(allocator,boid.Boids.init(positions));
}

    defer rl.closeWindow();

    while(!rl.windowShouldClose()){
        rl.beginDrawing();
        defer rl.endDrawing();
        
        for(b.items,0..) |_,i| {
            var item = &b.items[i];
            // item.update();
            item.updateAllboids(b);
            item.draw();
        }
              //boids.update();
        //boids.draw();
        rl.clearBackground(rl.Color.sky_blue);
    }
}
