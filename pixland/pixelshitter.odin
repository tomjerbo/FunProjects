package pixelshitter

import rl "vendor:raylib"
import rnd "core:math/rand"
import "core:math"

grid_size_x :i32: 128;
grid_size_y :i32: 64;
pixel_scaling_factor : f32 =6
pixel_buffer:[grid_size_x * grid_size_y]pixel
pixel_grid:[grid_size_x * grid_size_y]pixel
cursor :rl.Vector2 = rl.Vector2{0,0}
light_grid:[grid_size_x * grid_size_y]f32
spawn_block_type:pixel_type = pixel_type.sand

pixel :: struct {
    velocity: rl.Vector2,
    go_left: bool,
    speed: i32,
    density:f32,
    color: rl.Color,
    last_tick: i32,
    pixel_type: pixel_type,
}

pixel_type :: enum {
    air,
    smoke,
    acid,
    water,
    lava,
    sand,
    stone,
    obby,
    light,
}

main :: proc() {

    rl.InitWindow(i32(pixel_scaling_factor * f32(grid_size_x)), i32(pixel_scaling_factor * f32(grid_size_y)), "pixelshitter")
    screen_width := rl.GetScreenWidth()
    rl.SetTargetFPS(120)

    tick :i32 = 0
    for (!rl.WindowShouldClose())
    {
        rl.BeginDrawing()
        defer rl.EndDrawing()
        tick += 1
        rl.ClearBackground(rl.BLACK)

//        move_cursor(1)
        
        
        for l:i32; l < len(light_grid); l+=1{
            light_grid[l] = math.max(0.0, light_grid[l] * 0.95);
        }
        mouse_pos := rl.GetMousePosition() / pixel_scaling_factor
        spawn_x :i32 = clamp(i32(mouse_pos.x), 0, grid_size_x);
        spawn_y :i32 = clamp(i32(mouse_pos.y), 0, grid_size_y);
        cursor = { f32(spawn_x), f32(spawn_y) }
        
        spawn_idx :i32= grid_idx(spawn_x, grid_size_y - spawn_y - 1)
        
        if (rl.IsKeyDown(rl.KeyboardKey.ONE)) {
            spawn_block_type = pixel_type.sand
//            make_type(spawn_idx, pixel_type.sand)
        }
        else if (rl.IsKeyDown(rl.KeyboardKey.TWO)) {
            spawn_block_type = pixel_type.water
//            make_type(spawn_idx, pixel_type.water)
        }
        else if (rl.IsKeyDown(rl.KeyboardKey.THREE)) {
            spawn_block_type = pixel_type.stone
//            make_type(spawn_idx, pixel_type.stone)
        }
        else if (rl.IsKeyDown(rl.KeyboardKey.FOUR)) {
            spawn_block_type = pixel_type.lava
//            make_type(spawn_idx, pixel_type.lava)
        }
        else if (rl.IsKeyDown(rl.KeyboardKey.FIVE)) {
            spawn_block_type = pixel_type.smoke
//            make_type(spawn_idx, pixel_type.smoke)
        }
        else if (rl.IsKeyDown(rl.KeyboardKey.SIX)) {
            spawn_block_type = pixel_type.obby
//            make_type(spawn_idx, pixel_type.obby)
        }
        else if (rl.IsKeyPressed(rl.KeyboardKey.SEVEN)) {
            spawn_block_type = pixel_type.light
//            make_type(spawn_idx, pixel_type.light)
        }
        else if (rl.IsKeyDown(rl.KeyboardKey.EIGHT)) {
            spawn_block_type = pixel_type.acid
//            make_type(spawn_idx, pixel_type.acid)
        }
        else if (rl.IsKeyDown(rl.KeyboardKey.DELETE)) {
            spawn_block_type = pixel_type.air
//            make_type(spawn_idx, pixel_type.air)
        }
        else if (rl.IsKeyDown(rl.KeyboardKey.SPACE)) {
            bomb(i32(cursor.x), grid_size_y - i32(cursor.y) -1, 3)
        }
        
        if (rl.IsMouseButtonDown(rl.MouseButton.LEFT)) {
            make_type(spawn_idx, spawn_block_type)
        }

        for i:i32; i < len(pixel_type); i += 1 
        {
            
        t : pixel_type = pixel_type(i)
        for y:i32; y < grid_size_y; y += 1 {
            for x:i32; x < grid_size_x; x += 1 {

                if (t == pixel_type.smoke)
                {
                    y = grid_size_y - 1 - y;
                }
                pixel_idx := grid_idx(x,y);
                pixel := pixel_grid[pixel_idx];
                if (pixel.pixel_type == pixel_type.air || pixel.pixel_type == pixel_type.obby || pixel.last_tick >= tick || pixel.pixel_type != t) {
                    continue
                }
                pixel.last_tick = tick + 1;
//
//                if (y > 0 && !is_free(x, y-1) && pixel_grid[grid_idx(x,y-1)].density < pixel.density){
//                    pixel_grid[pixel_idx] = pixel_grid[grid_idx(x, y-1)]
//                    pixel_grid[grid_idx(x, y-1)] = pixel
//                    continue
//                }
                
                
                switch (pixel.pixel_type) {
                case pixel_type.air: break
                case pixel_type.water:
                    
                    if (can_move(x, y - 1, pixel.pixel_type)){
                        pixel.velocity = { 0, -1 };
                    }
                    if (can_move(x + i32(pixel.velocity.x), y + i32(pixel.velocity.y), pixel.pixel_type)) {
                        idx := grid_idx(x + i32(pixel.velocity.x), y + i32(pixel.velocity.y))

                        if (pixel_grid[idx].pixel_type == pixel_type.lava)
                        {
                            make_type(idx, pixel_type.smoke)
                            make_type(pixel_idx, pixel_type.stone)
                        }
                        else{
                            pixel_grid[pixel_idx] = pixel_grid[idx]
                            pixel_grid[idx] = pixel
                        }
                    }
                    else{
                        if (can_move(x, y - 1, pixel.pixel_type)){
                            pixel.velocity = { 0, -1 };
                        }
                        else if (can_move(x + 1, y, pixel.pixel_type)) {
                            pixel.velocity = {1, 0};
                        }
                        else if (can_move(x-1, y, pixel.pixel_type)) {
                            pixel.velocity = {-1, 0};
                        }
                        pixel_grid[pixel_idx] = pixel
                    }
                    
                    break
                
                case pixel_type.lava:
                    if (can_move(x, y - 1, pixel.pixel_type)){
                        pixel.velocity = { 0, -1 };
                    }
                    if (can_move(x + i32(pixel.velocity.x), y + i32(pixel.velocity.y), pixel.pixel_type)) {
                        idx := grid_idx(x + i32(pixel.velocity.x), y + i32(pixel.velocity.y))
                        
                        if (pixel_grid[pixel_idx].pixel_type == pixel_type.water)
                        {
                            make_type(pixel_idx, pixel_type.smoke)
                            make_type(idx, pixel_type.stone)
                        }
                        else
                        {
                            pixel_grid[pixel_idx] = pixel_grid[idx]
                            pixel_grid[idx] = pixel
                        }
                    }
                    else{
                        if (can_move(x, y - 1, pixel.pixel_type)){
                            pixel.velocity = { 0, -1 };
                        }
                        else if (can_move(x + 1, y, pixel.pixel_type)) {
                            pixel.velocity = {1, 0};
                        }
                        else if (can_move(x-1, y, pixel.pixel_type)) {
                            pixel.velocity = {-1, 0};
                        }
                        pixel_grid[pixel_idx] = pixel
                    }
                    radius :i32 = 4
                    add_light(x,y, radius)
                    break;

                case pixel_type.acid:
                    if (can_move(x, y - 1, pixel.pixel_type)){
                        pixel.velocity = { 0, -1 };
                    }
                    if (can_move(x + i32(pixel.velocity.x), y + i32(pixel.velocity.y), pixel.pixel_type)) {
                        idx := grid_idx(x + i32(pixel.velocity.x), y + i32(pixel.velocity.y))
                        
                        if (pixel_grid[idx].pixel_type == pixel_type.stone)
                        {
                            make_type(idx, pixel_type.smoke)
                            make_type(pixel_idx, pixel_type.water)
                        }
                        else
                        {
                            pixel_grid[pixel_idx] = pixel_grid[idx]
                            pixel_grid[idx] = pixel
                        }
                    }
                    else{
                        if (can_move(x, y - 1, pixel.pixel_type)){
                            pixel.velocity = { 0, -1 };
                        }
                        else if (can_move(x + 1, y, pixel.pixel_type)) {
                            pixel.velocity = {1, 0};
                        }
                        else if (can_move(x-1, y, pixel.pixel_type)) {
                            pixel.velocity = {-1, 0};
                        }
                        pixel_grid[pixel_idx] = pixel
                    }
                    radius :i32 = 9
                    add_light(x,y, radius)
                break;
                
                case pixel_type.smoke:
                    if (can_move(x, y + 1, pixel.pixel_type)){
                        pixel.velocity = { 0, 1 };
                    }
                    if (can_move(x + i32(pixel.velocity.x), y + i32(pixel.velocity.y), pixel.pixel_type)) {
                        idx := grid_idx(x + i32(pixel.velocity.x), y + i32(pixel.velocity.y))
                        pixel_grid[pixel_idx] = pixel_grid[idx]
                        pixel_grid[idx] = pixel
                    }
                    else{
                        if (can_move(x, y + 1, pixel.pixel_type)){
                            pixel.velocity = { 0, 1 };
                        }
                        else if (can_move(x + 1, y, pixel.pixel_type)) {
                            pixel.velocity = {1, 0};
                        }
                        else if (can_move(x-1, y, pixel.pixel_type)) {
                            pixel.velocity = {-1, 0};
                        }
                        pixel_grid[pixel_idx] = pixel
                    }
                break;
                
                case pixel_type.sand:
                    if (can_move(x, y - 1, pixel.pixel_type)){
                        pixel.velocity = { 0, -1 };
                    }
                    if (can_move(x + i32(pixel.velocity.x), y + i32(pixel.velocity.y), pixel.pixel_type)) {
                        idx := grid_idx(x + i32(pixel.velocity.x), y + i32(pixel.velocity.y))
                        pixel_grid[pixel_idx] = pixel_grid[idx]
                        pixel_grid[idx] = pixel
                    }
                    else {
                        if (can_move(x, y - 1, pixel.pixel_type)){
                            pixel.velocity = { 0, -1 };
                        }
                        else
                        if (can_move(x + 1, y - 1, pixel.pixel_type)) {
                            pixel.velocity = {1, -1};
                        }
                        else if (can_move(x - 1, y - 1, pixel.pixel_type)) {
                            pixel.velocity = {-1, -1};
                        }
                        pixel_grid[pixel_idx] = pixel
                    }
                    break
                case pixel_type.stone:
                    if (can_move(x, y - 1, pixel.pixel_type)){
                        pixel.velocity = { 0, -1 };
                    }
                    if (can_move(x + i32(pixel.velocity.x), y + i32(pixel.velocity.y), pixel.pixel_type)) {
                        idx := grid_idx(x + i32(pixel.velocity.x), y + i32(pixel.velocity.y))
                        pixel.velocity.x = 0
                        if (pixel_grid[idx].pixel_type == pixel_type.acid)
                        {
                            make_type(pixel_idx, pixel_type.smoke)
                            make_type(idx, pixel_type.water)
                        }
                        else
                        {
                            pixel_grid[pixel_idx] = pixel_grid[idx]
                            pixel_grid[idx] = pixel
                        }
                    }
                    else {
                        is_heavy :bool = true
                        for i:i32; i < 4; i+=1 {
                            if (is_type(x,y+i, pixel_type.stone) == false) {
                                is_heavy = false
                                break;
                            }
                        }
                        
                        if (is_heavy)
                        {
                            if (can_move(x - 1, y, pixel.pixel_type)){
                                pixel.velocity = { -1, 0 };
                            }
                            else if (can_move(x + 1, y, pixel.pixel_type)){
                                pixel.velocity = { 1, 0 };
                            }
                            pixel_grid[pixel_idx] = pixel
                        }
                    }
                    break
                case pixel_type.obby:
                    break
                case pixel_type.light:
                    radius :i32 = 24
                    add_light(x,y, radius)
                    break
                }
                
            }
        }
        }
        
        offset :rl.Vector2 = {pixel_scaling_factor / 2, pixel_scaling_factor / 2}
        
        display_light := rl.IsKeyDown(rl.KeyboardKey.TAB)
        
        for y :i32; y < grid_size_y; y += 1 {
            for x:i32; x < grid_size_x; x += 1 {
                pixel_idx := grid_idx(x,y);
                pixel := pixel_buffer[pixel_idx];
                pixel_color := pixel.color;
                if (pixel.pixel_type != pixel_type.air || display_light) {
                    if (pixel.pixel_type != pixel_type.light)
                    {
                        pixel_color = color_scale(pixel_color, math.max(light_grid[pixel_idx], 0.2));
                    }
                    
                    if (display_light)
                    {
                        pixel_color = color_scale(rl.WHITE, light_grid[pixel_idx]);
                    }
                    rl.DrawRectangleV({ f32(x) * pixel_scaling_factor, f32(rl.GetScreenHeight()) - f32(y+1) * pixel_scaling_factor}, pixel_scaling_factor, pixel_color)
                }
            }
        }

        rl.DrawFPS(4,4)
        pixel_buffer = pixel_grid
        rl.DrawRectangleV(cursor * pixel_scaling_factor, pixel_scaling_factor, rl.PINK) 
    }
}



grid_idx :: proc(x, y: i32) -> i32{
    return y * grid_size_x + x;
}

is_free :: proc(x, y:i32) -> bool
{
    if in_bounds(x,y) {
        return pixel_grid[grid_idx(x,y)].pixel_type == pixel_type.air;
    }
    
    return false;
}


in_bounds :: proc(x,y:i32) -> bool {
    return (x >= 0 && y >= 0 && x < grid_size_x && y < grid_size_y)
}

move_type :: enum{
    no,
    move,
    swap,
}

is_type :: proc(x, y:i32, my_type: pixel_type) -> bool {
    if (in_bounds(x,y) == false ){
        return false;
    }
    
    return pixel_grid[grid_idx(x,y)].pixel_type == my_type;
}

can_move :: proc(x,y:i32, my_type:pixel_type) -> bool
{
    if (in_bounds(x,y) == false) { 
        return false; 
    }
    
    other_type := pixel_grid[grid_idx(x,y)].pixel_type;
    switch(my_type) {
    case pixel_type.air: break;
    case pixel_type.lava:
        if (other_type == pixel_type.air || other_type == pixel_type.smoke || other_type == pixel_type.water || other_type == pixel_type.acid){
            return true
        }
        break;
    case pixel_type.acid:
        if (other_type == pixel_type.air || other_type == pixel_type.smoke || other_type == pixel_type.water || other_type == pixel_type.stone){
            return true
        }
        break;
    case pixel_type.smoke:
        if (other_type == pixel_type.air){
            return true
        }
        break;
     
     case pixel_type.sand: 
         if (other_type == pixel_type.water || other_type == pixel_type.air || other_type == pixel_type.smoke || other_type == pixel_type.lava || other_type == pixel_type.acid){
             return true
         }
     break;
     
     case pixel_type.stone: 
         if (other_type == pixel_type.water || other_type == pixel_type.air || other_type == pixel_type.sand || other_type == pixel_type.smoke || other_type == pixel_type.lava || other_type == pixel_type.acid)
         {
             return true
         }
     break;
    
    case pixel_type.obby:
        break;
     
     case pixel_type.water:
         if (other_type == pixel_type.air || other_type == pixel_type.smoke || other_type == pixel_type.lava)
         {
             return true
         }
     break;
     
     case pixel_type.light: break;
    }
    
    return false
}

bomb :: proc(x,y,radius:i32) {
    for a:i32; a < radius * 2; a+=1 {
        for b:i32; b < radius * 2; b+=1 {
            if (in_bounds(x+a-radius,y+b-radius))
            {
                if (is_type(x+a-radius, y+b-radius, pixel_type.air) == true){
                    continue
                }
                make_type(grid_idx(x+a-radius,y+b-radius), pixel_type.smoke)
            }
        }
    } 
}



make_type :: proc(idx:i32, type:pixel_type)
{
    p := pixel_grid[idx]
    switch (type)
    {
        case pixel_type.light: 
            p.pixel_type = pixel_type.light
            p.velocity = {0,0}
            p.density = 9999
            p.speed = 1
            p.color = rl.WHITE
            break;
        case pixel_type.air:
            p.pixel_type = pixel_type.air
            p.velocity = {0,-1}
            p.density = 0
            p.speed = 1
            break;
        
        case pixel_type.water:
            p.pixel_type = pixel_type.water
            p.velocity = {0,-1}
            p.color = color_scale(rl.SKYBLUE, rnd.float32_range(0.85,1))
            p.speed = 1
            p.density = 5
            break;

        case pixel_type.smoke:
            p.pixel_type = pixel_type.smoke
            p.color = color_scale(rl.DARKGRAY, rnd.float32_range(0.8,1))
            p.density = -10
            p.speed = 1
            p.velocity = {0, 1}
            break;

        case pixel_type.lava:
            p.pixel_type = pixel_type.lava
            p.color = color_scale(rl.RED, rnd.float32_range(0.6,0.8))
            p.density = 5
            p.speed = 1
            p.velocity = {0, -1}
            break;

        case pixel_type.sand:
            p.pixel_type = pixel_type.sand
            p.color = color_scale(rl.YELLOW, rnd.float32_range(0.75,1))
            p.velocity = {0,-1}
            p.speed = 3
            p.density = 10
            break;

        case pixel_type.stone:
            p.pixel_type = pixel_type.stone
            p.color = color_scale(rl.GRAY, rnd.float32_range(0.5,1))
            p.density = 20
            p.speed = 2
            p.velocity = {0, -1}
            break;
        
        case pixel_type.obby:
            p.pixel_type = pixel_type.obby
            p.color = color_scale(rl.PURPLE, rnd.float32_range(0.5,1))
            p.density = 99999
            p.speed = 2
            p.velocity = {0, 0}
            break;
        
        case pixel_type.acid:
            p.pixel_type = pixel_type.acid
            p.color = color_scale(rl.GREEN, rnd.float32_range(0.8,1))
            p.density = 2
            p.speed = 1
            p.velocity = {0, -1}
            break;
    }
    
    pixel_grid[idx] = p
}

move_cursor :: proc(speed:f32) {
    direction := rl.Vector2{0,0}
    if (rl.IsKeyDown(rl.KeyboardKey.LEFT)){
        direction.x -= 1 
    }
    if (rl.IsKeyDown(rl.KeyboardKey.RIGHT)){
        direction.x += 1
    }
    if (rl.IsKeyDown(rl.KeyboardKey.DOWN)){
        direction.y += 1
    }
    if (rl.IsKeyDown(rl.KeyboardKey.UP)){
        direction.y -= 1
    }
    
    if (in_bounds(i32(cursor.x+direction.x*speed), i32(cursor.y+direction.y*speed)) == false) {
        return
    }
    
    cursor.x += direction.x*speed
    cursor.y += direction.y*speed
}

color_scale :: proc(in_color:rl.Color, factor: f32) -> rl.Color {
    r: f32 = f32(in_color.r) / 255
    g: f32 = f32(in_color.g) / 255
    b: f32 = f32(in_color.b) / 255
    
    return rl.Color{u8(r*factor * 255), u8(g*factor * 255), u8(b*factor * 255), 255}
}

add_light :: proc(x,y,radius:i32) {
    pixel_idx := grid_idx(x,y)
    for a:i32; a < radius * 2; a+=1 {
        for b:i32; b < radius * 2; b+=1 {
            if (in_bounds(x+a-radius,y+b-radius))
            {
                dst := rl.Vector2Distance({f32(x),f32(y)}, {f32(x + a - radius), f32(y + b - radius)})
                dst = math.clamp(f32(0.0), f32(radius), dst)
                dst = math.unlerp( f32(radius), 0.0, dst)
                light := light_grid[pixel_idx + a - radius + ((b - radius) * grid_size_x)]
                light_grid[pixel_idx + a - radius + ((b - radius) * grid_size_x)] = math.max(dst, light)
            }
        }
    }
}