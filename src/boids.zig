const std = @import("std");
const rl = @import("raylib");


var color = rl.Color.black;
var sizes: f32 = 10;

pub const Boids = struct{
    pos: rl.Vector2,
    color: rl.Color,
    velocity: rl.Vector2,    
    protected: f32 = 20,
    avoidfactor:f32 = 0.05,
    machingfactor: f32 = 0.05,
    centeringfactor:f32 = 0.0005,
    turnfactor:f32 = 0.2,
    maxspeed:f32 = 2,
    pub fn init(pos:rl.Vector2)Boids{
        return Boids {
            .pos = rl.Vector2{.x=pos.x,.y=pos.y},
            .velocity= rl.Vector2{.x=@as(f32, 1),.y=@as(f32,1)},
            .color = color,
        };
    }
    pub fn draw(self: *Boids) void {
        const size:f32= 15; 
        const angle = std.math.atan2(self.velocity.y, self.velocity.x);

        const vertex1 = rl.Vector2{
            .x = self.pos.x + std.math.cos(angle) * size,
            .y = self.pos.y + std.math.sin(angle) * size,
        };

        const vertex2 = rl.Vector2{
            .x = self.pos.x + std.math.cos(angle + 2.5) * size * 0.6,
            .y = self.pos.y + std.math.sin(angle + 2.5) * size * 0.6,
        };

        const vertex3 = rl.Vector2{
            .x = self.pos.x + std.math.cos(angle - 2.5) * size * 0.6,
            .y = self.pos.y + std.math.sin(angle - 2.5) * size * 0.6,
        };
        rl.drawTriangleLines(vertex1,vertex2,vertex3,self.color);
    }
    pub fn update(self: *Boids) void {
        if(self.pos.x < 0 or self.pos.x > 1280 ) self.velocity.x = -self.velocity.x;
        if(self.pos.y < 0 or self.pos.y > 720) self.velocity.y = -self.velocity.y;

        self.pos.x += self.velocity.x;
        self.pos.y += self.velocity.y;
    }
    pub fn distance(pos1:rl.Vector2,pos2:rl.Vector2) f32{
        return std.math.sqrt((pos1.x - pos2.x)*(pos1.x - pos2.x)+(pos1.y - pos2.y)*(pos1.y - pos2.y));
    }
    pub fn updateAllboids(self: *Boids,items: std.ArrayList(Boids)) void {
        var close_dy:f32 = 0;
        var close_dx:f32 = 0;
        var xvel_avr:f32 =0; 
        var neighboring_boids:f32=0; 
        var yvel_avg:f32=0; 
        var xpos_avg:f32 = 0;
        var ypos_avg:f32 = 0;
        for(items.items,0..) |_,i|{
            const item = items.items[i];
            if(self != &item and distance(self.pos,item.pos) <= self.protected){
                close_dx += self.pos.x - item.pos.x;
                close_dy += self.pos.y - item.pos.y;

                xvel_avr += item.velocity.x;
                yvel_avg += item.velocity.y;

                xpos_avg += item.pos.x;
                ypos_avg += item.pos.y;

                neighboring_boids += 1;

                self.velocity.x += close_dx * self.avoidfactor;
                self.velocity.y += close_dy * self.avoidfactor;

            }
        }

        if(neighboring_boids > 0){
            xvel_avr = xvel_avr/neighboring_boids;
            yvel_avg = yvel_avg/neighboring_boids;
            xpos_avg = xpos_avg/neighboring_boids;
            ypos_avg = ypos_avg/neighboring_boids;
            self.velocity.x += (((xvel_avr - self.velocity.x)*self.machingfactor)+(xpos_avg - self.pos.x)*self.centeringfactor);
            self.velocity.y += (((yvel_avg - self.velocity.y)*self.machingfactor)+(ypos_avg - self.pos.y)*self.centeringfactor);

        } 
        const spped = std.math.sqrt(self.velocity.x*self.velocity.x + self.velocity.y*self.velocity.y);
        if(spped > self.maxspeed){
            self.velocity.x = (self.velocity.x/spped)*self.maxspeed;
            self.velocity.y = (self.velocity.y/spped)*self.maxspeed;
        }
        self.pos.x = self.pos.x + self.velocity.x;
        self.pos.y = self.pos.y + self.velocity.y;

        if(self.pos.x < 30){
            self.velocity.x = self.velocity.x + self.turnfactor;

        }
        if(self.pos.x > 1240){
            self.velocity.x = self.velocity.x - self.turnfactor;

        }
        if(self.pos.y < 30){
            self.velocity.y = self.velocity.y + self.turnfactor;

        }
        if(self.pos.y > 700){
            self.velocity.y = self.velocity.y - self.turnfactor;

        }
        self.pos.x += self.velocity.x;
        self.pos.y += self.velocity.y;

    }

};
