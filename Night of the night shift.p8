pico-8 cartridge // http://www.pico-8.com
version 43
__lua__
function _init()
	init_game()
 init_player()
 init_enemies()
 init_customers()
 init_bullets()
 init_pickups()
 init_modifiers()
 init_game_ui()
end

function _update()
 if game_screen == 0 then
  update_titlescreen()
  music(0,0,12)
 elseif game_screen == 1 then
		update_player()
		update_enemies()
		update_bullets()
		update_pickups()
		update_customers()
		update_game_time()
		update_game_ui()
	elseif game_screen == 2 then
	 update_choice_menu()
	elseif game_screen == 3 then
	 update_results_menu()
	end
end

function _draw()
 cls()
 if game_screen == 0 then
  draw_titlescreen()
 elseif game_screen == 1 then
	 map()										--parameters important for later
	 dcam()
	 draw_player()
	 draw_enemies()
	 draw_bullets()
	 draw_pickups()
	 draw_customers()
	 --draw_cursor()
	 --dcam()
	 draw_game_ui()
	elseif game_screen == 2 then
	 camera() 
	 draw_choice_menu()
	elseif game_screen == 3 then
	 camera()
	 draw_results_menu()
 end
end
-->8
function init_player()
--player starting location
--probably add health + other
	spp=1
	pay_timer=30
	hurt_ready=1
	hurt_timer=30
	player = {
	x = 63,
 y = 63,
 money=0,
 max_health=3,
 current_health=3,
 score=0,
 zombie_kills=0,
 customer_checkouts=0,
 speed=1,
 bullet_speed=1.5,
 bullet_damage=3,
 fire_rate=0.3,
 checkout_speed=30,
 hurt_tick=0,
 vamp=0,
 phantom=0,
 aoe_bullet=0
 }
end

function update_player()
--probably check health+other
	--mouse_pos_x=stat(32)
 
		if mouse_pos_x >= 63 then
			if spp<3.9 then
	 		spp=spp+.1
			else
				spp=1
			end
		elseif mouse_pos_x <= 63 then
			if spp<6.9 then
	 		spp=spp+.1
			else
				spp=4
			end
		end
	move(player)
	if pay_timer<=0 then
	 pay_timer=30
	 player.money+=5
	else
	 pay_timer-=0.1
	end
	
	if hurt_ready==1 then
		for e in all(enemies) do
   if hurt_tick==0 and distance_check(player,e)<5 then 
		 	player.current_health-=1
		 	hurt_tick=1
		 	if player.current_health<=0 then
     win=0
     game_screen=3		 	
		 	end
		 	hurt_ready=0
		 	hurt_timer=30
		 end
		end
	else
		hurt_timer-=1
	end
	if hurt_timer<=0 then
	 hurt_ready=1
	end
	hurt_tick=0
	
end

function draw_player()
	spr(spp,player.x,player.y)
end

function move(player_object)
	local lx = player_object.x
	local ly = player_object.y
	
	if btn(➡️) then
	 player_object.x+=(1*player.speed)
	elseif btn(⬅️) then
		player_object.x-=(1*player.speed)
	end
	
	if collide(player_object) then
		player_object.x=lx
	end
	
	if btn(⬆️) then
		player_object.y-=(1*player.speed)
	elseif btn(⬇️) then
		player_object.y+=(1*player.speed)
	end
	
	if collide(player_object) then
		player_object.y = ly
	end
	
end

function collide(player_object)
	local tl={x=player_object.x,y=player_object.y}
	local br={x=player_object.x+7,y=player_object.y+7}
	
	local c1=fget(mget(tl.x/8,tl.y/8),0)
	local c2=fget(mget(tl.x/8,br.y/8),0)
	local c3=fget(mget(br.x/8,tl.y/8),0)
	local c4=fget(mget(br.x/8,br.y/8),0)

	if c1 or c2 or c3 or c4 then
		return true
	else
		return false
	end
end

function reset_player()
 bullets = {}
 player.x = 63
 player.y = 63
 player.money=0
 player.max_health=3
 player.current_health=3
 player.score=0
 player.zombie_kills=0
 player.customer_checkouts=0
 player.speed=1
 player.bullet_speed=1.5
 player.bullet_damage=3
 player.fire_rate=0.3
 player.checkout_speed=1
 player.vamp=0
 player.phantom=0
 player.aoe_bullet=0
end
-->8
function init_enemies()
	enemies = {}
	enemy_corpses={}
	enemy_speed = 0.4
	enemy_max_health_mult = 1
	enemy_spawn_timer=0
	enemy_spawn_number=1
	enemy_spawn_timer_mult = 1
	enemy_spawn_number_mult = 1
	enemy_target_range = 25
	vamp_count=0
end

function update_enemies()
 spawn_enemies()
 for ce in all(enemy_corpses) do
	ce.timer-=1
		if ce.timer <= 0 then
			del(enemy_corpses,ce)
	 end
	end
	for e in all(enemies) do
		for b in all(bullets) do
			if abs(e.x-b.x)<5 and abs(e.y-b.y)<8 then
				del(bullets,b)
				e.current_health-=b.damage
				if player.aoe_bullet == 1 then
				 for ne in all(enemies) do
				  if distance_check(e,ne)<8 and ne != e then
				   ne.current_health-=(b.damage*0.5)
				  end
				 end
				end
				if(e.current_health<=0) then
					if(rnd(1)<0.3) then
					 spawn_pickup(e)
					end
					add(enemy_corpses,{timer = 150, x = e.x,y = e.y,corpselol =flr(rnd(3))+35})
					del(enemies,e)
					if vamp == 1 then
					 vamp_count+=1
					 if vamp_count >= 10 and player.current_health<player.max_health then
					  vamp_count=0
					  player.current_health+=1
					 end
					end
					player.score+=5
					player.zombie_kills+=1
				end
			end
		end
		move_enemies(e)
	end
end

function draw_enemies()
	for e in all(enemies) do
			spr(32,e.x,e.y)
	end
	for ce in all(enemy_corpses) do
		spr(ce.corpselol,ce.x,ce.y)
	end
end

function move_enemies(e)
	--local lx = e.x
	--local ly = e.y
	--movement should be
	--1. enemy spawns
	--2. enemy moves to random
	--   point in store (movement 0)
	--3. enemy moves back and forth
	--   (movement 1+2)  
	--4. enemies lock to player
	--   or customer if in range
	--   (at any point)
	--   (movement 3)
	for c in all(customers) do
	 if distance_check(c,e)<enemy_target_range then
	  e.movement=4
	 end
	end
 if distance_check(player,e)<enemy_target_range then
	 e.movement=3
	end
	 
	if e.movement == 0 then
		e.enemy_angle=atan2(e.target_x-e.x, e.target_y-e.y)
  e.enemy_dy=sin(e.enemy_angle)*e.speed
		e.enemy_dx=cos(e.enemy_angle)*e.speed
		
		check_x_collision(e,e.enemy_dx)
		check_y_collision(e,e.enemy_dy)
  
		if(abs(e.target_x-e.x)<4) then
		 if(abs(e.target_y-e.y)<4) then
		  e.movement=1
		 end
		end
 elseif e.movement == 1 then
  if e.swap == 1 then
			if e.counter <= 6 then
				e.x-=1
				check_x_collision(e,-1)
				e.counter+=1 
			else
				e.swap=2
				e.counter=0
				if(rnd(1)<0.2) then
				 e.movement=2
				end
			end
		elseif e.swap == 2 then
			if e.counter <= 6 then
				e.x+=1
				check_x_collision(e,1)
				e.counter+=1
			else
				e.swap=1
				e.counter=0
				if(rnd(1)<0.2) then
				 e.movement=2
				end
			end
	 end
 elseif e.movement == 2 then
  if e.swap == 1 then
			if e.counter <= 6 then
				e.y-=1
				check_y_collision(e,-1)
				e.counter+=1 
			else
				e.swap = 2
				e.counter = 0
				if(rnd(1)<0.2) then
				 e.movement=1
				end
			end
		elseif e.swap == 2 then
			if e.counter <= 6 then
				e.y+=1
				check_y_collision(e,1)
				e.counter+=1
			else
					e.swap = 1
					e.counter=0
					if(rnd(1)<0.2) then
				  e.movement=1
				 end
	  end
  end
	elseif e.movement==3 then
		e.enemy_angle=atan2(player.x-e.x, player.y-e.y)
  e.enemy_dy=sin(e.enemy_angle)*e.speed
		e.enemy_dx=cos(e.enemy_angle)*e.speed
		
		check_x_collision(e,e.enemy_dx)
		check_y_collision(e,e.enemy_dy)
		
	elseif e.movement==4 then
	 local closest_dist=1000
	 local current_dist = 0
	 local close_customer_x = 0
	 local close_customer_y = 0
	 for c in all(customers) do
	  current_dist = distance_check(c,e)
	   if current_dist<closest_dist then
	    closest_dist = current_dist
	    close_customer_x=c.x
	    close_customer_y=c.y
	   end
	 end
  e.target_x = close_customer_x
  e.target_y = close_customer_y
		e.enemy_angle=atan2(e.target_x-e.x, e.target_y-e.y)
  e.enemy_dy=sin(e.enemy_angle)*e.speed
		e.enemy_dx=cos(e.enemy_angle)*e.speed
		
		--e.x+=e.enemy_dx
		check_x_collision(e,e.enemy_dx)
		--e.y+=e.enemy_dy
		check_y_collision(e,e.enemy_dy)
 end
end

 
function spawn_enemies()
 local max_health = 0
 if enemy_spawn_timer<=0 and #enemies < 30 then
  for i=enemy_spawn_number,0,-1 do
   max_health=(rnd(4)+5)*enemy_max_health_mult
 	 add(enemies,{
 	 x=0,
 	 y=0,
 	 max_health=max_health,
 	 current_health=max_health,
 	 movement=0,
 	 swap=1,
 	 counter=1,
 	 enemy_angle=0,
 	 enemy_dy=0,
 	 enemy_dx=0,
 	 spawned=0,
 	 speed=enemy_speed,
 	 target_x=0,
 	 target_y=0
 	 })
 	 for e in all(enemies) do
 	  spawn_and_set_dest(e)
   end --for all enemies
  enemy_spawn_timer=(rnd(12)+8)*enemy_spawn_timer_mult
  enemy_spawn_number=flr((rnd(2)+1)*enemy_spawn_number_mult)
  end -- for enemies spawned
 end --if ready to spawn
 enemy_spawn_timer-=0.1
 
end -- end of func

function distance_check(player,e)
	local dx = player.x-e.x 
	local dy = player.y-e.y
	local dist = sqrt(dx^2+dy^2)
	return dist
end

function check_x_collision(object,dx)
  local lx = object.x
  object.x+=dx
  if collide(object) then
		 object.x = lx
		 local move_y = object.y
		 if (object.target_y-object.y)>=0 then
		  object.y+=(1*object.speed)
		 else
		  object.y-=(1*object.speed)
		 end
		 if collide(object) then
		  object.y = move_y
		 end
		end
end

function check_y_collision(object,dy)
  local ly = object.y
  object.y+=dy
  if collide(object) then
		 object.y = ly
		 local move_x = object.x
		 if (object.target_x-object.x)>=0 then
		  object.x+=(1*object.speed)
		 else
		  object.x-=(1*object.speed)
		 end
		 if collide(object) then
		  object.x=move_x
		 end
		end
end

function spawn_and_set_dest(object)
 if object.spawned == 0 then
 	object.spawned = 1
 	if game_map==0 then
 	 object.x=(rnd(4)+5)*8
 	 object.y=1*8
 	elseif game_map==1 then
 	 object.y=(rnd(2)+6)*8
 	 if rnd(1)<0.5 then
 	  object.x=24*8
 	 else
 	  object.x=37*8
 	 end --set y on map 1
 	end --figure out map 0 vs 1
 	if game_map == 0 then
	  object.target_x = (rnd(14)+1)*8	  
	 elseif game_map == 1 then
	  object.target_x = (rnd(14)+24)*8
	 end --get rand x target
	 object.target_y = (rnd(14)+1)*8
 end --if not spawned yet
end

function reset_enemies()
 enemies = {}
 enemies_corpses={}
 enemy_speed = 0.45
	enemy_max_health_mult = 1
	enemy_spawn_timer=0
	enemy_spawn_number=1
	enemy_spawn_timer_mult = 1
	enemy_spawn_number_mult = 1
	enemy_target_range = 25
	vamp_count=0
end
-->8
function init_bullets()
 mouse_pos_x=0
 mouse_pos_y=63
 poke(0x5f2d,1)
 
 bullet_last_fired=0
 bullet_ready=false
 
	bullets = {}
end

function update_bullets()
	if time()>(bullet_last_fired+player.fire_rate) then
		bullet_last_fired=time()
		bullet_ready=true
	end
	shoot()
	for b in all(bullets) do
		b.x+=b.bullet_dx
		b.y+=b.bullet_dy
		if player.phantom == 0 then
			if bullet_collide(b) then
			 del(bullets,b)
			end
		end
		if #bullets>256 then
		 deli(bullets,1)
		end
	end
end

function draw_cursor()
 local map_x = stat(32) + (player.x-63)
 local map_y = stat(33) + (player.y-63)
	spr(48,map_x,map_y)
end

function draw_bullets()
 for b in all(bullets) do
		spr(9+player.phantom,b.x,b.y)
	end
end

function shoot()
	if bullet_ready==true then
	 local closest_dist = 1000
	 local current_dist = 0
	 local close_enemy_x = 0
	 local close_enemy_y = 0
	 sfx(00)
	  for e in all(enemies) do
	   current_dist = distance_check(player,e)
	   if current_dist<closest_dist then
	    closest_dist = current_dist
	    close_enemy_x=e.x
	    close_enemy_y=e.y
	   end
	  end
	  
	 --mouse_pos_x=stat(32) + (player.x-63)
		--mouse_pos_y=stat(33) + (player.y-63)
		--angle=atan2(mouse_pos_x-player.x, mouse_pos_y-player.y)
	 angle=atan2(close_enemy_x-player.x, close_enemy_y-player.y)
	
		add(bullets,{
		x=player.x,
		y=player.y,
		bullet_dy=sin(angle)*player.bullet_speed,
		bullet_dx=cos(angle)*player.bullet_speed,
		damage=player.bullet_damage
		})
		bullet_ready=false
	end
end

function bullet_collide(player_object)
	local tl={x=player_object.x,y=player_object.y}
	local br={x=player_object.x+3,y=player_object.y+3}
	
	local c1=fget(mget(tl.x/8,tl.y/8),0)
	local c2=fget(mget(tl.x/8,br.y/8),0)
	local c3=fget(mget(br.x/8,tl.y/8),0)
	local c4=fget(mget(br.x/8,br.y/8),0)

	if c1 or c2 or c3 or c4 then
		return true
	else
		return false
	end
end
-->8
function dcam()
	camera(player.x-63,player.y-63)
end

function init_modifiers()
 buffs = {{1,"⬆️ speed"},
 					    {2,"⬆️ bullet speed"},
 					    {3,"⬆️ bullet damage"},
 					    {4,"kill 10 zombies\nto heal 1"},
 					    {5,"⬆️ fire rate"},
 					    {6,"bullets travel\nthrough walls"},
 					    {7,"bullets also deal\n1/2 dmg aoe"},
 					    {8,"checkout customers\nfaster"},
 					    {9,"⬆️ max health"} 					    
									 }
	debuffs = {{1,"⬆️ zombie speed"},
			         {2,"⬆️ zombie health"},
			         {3,"⬆️ zombie count"},
			         {4,"⬆️ zombie spawn rate"},
			         {5,"⬆️ zombie target range"},
			         {6,"⬇️ speed"},
			         {7,"⬇️ damage"},
			         {8,"⬇️ fire rate"},
			         {9,"⬇️ bullet speed"}
            }
 current_choice_buffs = {}
 current_choice_debuffs = {}
 selection_costs={}
end

function get_choice_options()
 local choice_1_buff = flr(rnd(#buffs))+1
 local choice_2_buff = flr(rnd(#buffs))+1
 local choice_3_buff = flr(rnd(#buffs))+1
 local choice_1_debuff = flr(rnd(#debuffs))+1
 local choice_2_debuff = flr(rnd(#debuffs))+1
 local choice_3_debuff = flr(rnd(#debuffs))+1

 local selection_1_cost = flr(rnd(20))+20
 local selection_2_cost = flr(rnd(20))+20
 local selection_3_cost = flr(rnd(20))+20
 
 add(current_choice_buffs,choice_1_buff)
 add(current_choice_buffs,choice_2_buff)
 add(current_choice_buffs,choice_3_buff)
 add(current_choice_debuffs,choice_1_debuff)
 add(current_choice_debuffs,choice_2_debuff)
 add(current_choice_debuffs,choice_3_debuff) 

 add(selection_costs,selection_1_cost)
 add(selection_costs,selection_2_cost)
 add(selection_costs,selection_3_cost)
 add(selection_costs,0)
end

function clear_choices()
 current_choice_buffs = {}
 current_choice_debuffs = {}
 selection_costs={}
end
--modifiers
--[[
buffs:
1. increase player speed
2. increase bullet speed
3. increase bullet damage
4. kill x num enemies to heal 1
5. increase fire rate
6. one-time - phantom bullet - go through walls
7. aoe bullets - deal 1/2 dmg aoe
8. customer checkout rate increase

debuffs:
1. increase enemy speed
2. increase enemy health
3. increase enemy count
4. increase enemy spawn rate
5. increase target range
6. decrease player speed
7. decrease bullet speed
8. decrease bullet damage
9. decrease player fire rate
]]
function add_buff_modifier(x)
 if x == 1 then
  player.speed+=0.3
 elseif x == 2 then
  player.bullet_speed+=0.5
 elseif x == 3 then
  player.bullet_damage+=1.5
 elseif x == 4 then
  if player.vamp == 0 then
   player.vamp = 1
  else
   player.bullet_damage+=0.75
  end
 elseif x == 5 then
  player.fire_rate-=0.05
  if player.fire_rate<=0.05 then
   player.fire_rate=0.05
  end
 elseif x == 6 then
  if player.phantom == 0 then
   player.phantom = 1
  else
   player.bullet_speed+=0.3
  end
 elseif x == 7 then
  if player.aoe_bullet == 0 then
   player.aoe_bullet = 1
  else
   player.fire_rate-=0.04
   if player.fire_rate<=0.05 then
    player.fire_rate=0.05
   end
  end
 elseif x == 8 then
  player.checkout_speed+=12
 elseif x == 9 then
  player.max_health+=1
  if player.current_health<player.max_health then
   player.current_health+=1
  end
 end
end
--[[
debuffs:
1. increase enemy speed
2. increase enemy health
3. increase enemy count
4. increase enemy spawn rate
5. increase target range
6. decrease player speed
7. decrease bullet speed
8. decrease bullet damage
9. decrease player fire rate
]]
function add_debuff_modifier(x)
 if x == 1 then
  enemy_speed+=0.1
 elseif x == 2 then
  enemy_max_health_mult+=0.3
 elseif x == 3 then
  enemy_spawn_number_mult+=0.2
 elseif x == 4 then
  enemy_spawn_timer_mult-=0.04
  if enemy_spawn_timer_mult<=0.4 then
   enemy_spawn_timer_mult=0.4
  end
 elseif x == 5 then
  enemy_target_range+=5
 elseif x == 6 then
  player.speed-=0.08
  if player.speed <=0.3 then
   player.speed = 0.3
  end
 elseif x == 7 then
  player.bullet_speed-=0.1
  if player.bullet_speed<=0.5 then
   player.bullet_speed=0.5
  end
 elseif x == 8 then
  player.bullet_damage-=0.5
 elseif x == 9 then
  player.fire_rate+=0.04
  if player.fire_rate>=1.5 then
   player.fire_rate=1.5
  end
 end
end
-->8
function init_game_ui()
	health_state=11
	barw=0
	player_offset_x=0
	player_offset_y=0
	game_time_hr=0
	game_time_min=0
	game_time_cnt=0
	harder_shift=0
	even_harder_shift=0
end

function update_game_ui()
 barw=36*player.current_health/player.max_health
 update_cust_barw()
 if (player.current_health/player.max_health)>=1.00 then
  health_state=11
 end
 if (player.current_health/player.max_health)<=0.67 then
  health_state=10
 end
 if (player.current_health/player.max_health)<=0.34 then
  health_state=8
 end
 player_offset_x=player.x-63
	player_offset_y=player.y-63
end

function update_game_time()
 game_time_cnt+=1
 --pico runs at 30fps
 --30 = 1sec
 --1800 frames = 1 min
 if game_time_cnt == 450 then
  game_time_min += 3
  game_time_cnt = 0
  if game_time_min >= 6 then
   game_time_min = 0
   game_time_hr+=1
  end
 end
 if harder_shift == 0 and game_time_hr == 12 then
  harder_shift = 1
  enemy_spawn_number_mult+=0.2
 end
 if even_harder_shift == 0 and game_time_hr == 15 then
  even_harder_shift = 1
  enemy_spawn_number_mult+=0.3
 end
 if game_time_hr == 18 then
  win = 1
  game_screen = 3
 end
end

function draw_game_ui()
 draw_health()
 draw_score()
 draw_money()
 draw_game_time()
 for c in all(customers) do
  if c.at_checkout==1 then
   draw_checkout_bar(c)
  end
 end
end

function draw_health()
	rect(player_offset_x,
	     player_offset_y+1,
	     player_offset_x+41,
	     player_offset_y+9,
	     12)
	rectfill(player_offset_x+2,
	     player_offset_y+3,
	     player_offset_x+3+barw,
	     player_offset_y+7,
	     health_state)
end

function draw_score()
 print("\#7score: " .. player.score,
 player_offset_x,
 player_offset_y+12,
 0)
end

function draw_money()
 print("\#7money: $" .. player.money,
 player_offset_x,
 player_offset_y+112,
 0)
end

function draw_game_time()
 if game_time_hr<12 then
  print("\#7" ..
      game_time_hr .. ":"
      .. game_time_min .. "0 pm",
      player_offset_x,
      player_offset_y+20,
      0)
 elseif game_time == 12 then
  print("\#7" ..
      (game_time_hr) .. ":"
      .. game_time_min .. "0 am",
      player_offset_x,
      player_offset_y+20,
      0)
 else
  print("\#7" ..
      (game_time_hr-12) .. ":"
      .. game_time_min .. "0 am",
      player_offset_x,
      player_offset_y+20,
      0)
 end
end

function update_cust_barw()
 for c in all(customers) do
  c.cust_barw=20*(c.shop_delay-c.shop_cnt)/c.shop_delay
 end
end

function draw_checkout_bar(c)
	rect(c.x-6,
	     c.y+8,
	     c.x+14,
	     c.y+12,
	     12)
	rectfill(c.x-6,
	     c.y+8,
	     c.x-6+c.cust_barw,
	     c.y+12,
	     11)
	print("🅾️",
 c.x,
 c.y+14,
 0)
end

function reset_game_time()
 game_time_hr = 6
 game_time_min = 0
 game_time_cnt = 0
 harder_shift=0
	even_harder_shift=0
end

-->8
function init_game()
	game_screen=0
	game_map=0
	selection=1
	win=0
	selected_option={8,8,8,8}
end

function update_choice_menu()
 if game_screen==2 then
  if btnp(⬆️) then
		 selection-=1
	 elseif btnp(⬇️) then
	 	selection+=1
	 end
	 
	 if selection>4 then
	  selection=1
	 elseif selection<1 then
	  selection=4
	 end
	 
	 if btnp(❎) then
		 if (player.money-selection_costs[selection])>=0 then
    player.money-=selection_costs[selection]
		  menu_selection()
		  game_screen = 1
		 end
	 end
 end
end

-- four options
-- one for each choice
-- then one for continue
-- or just press ❎ for skip

function menu_selection()
 if selection==0 then
  add_buff_modifier(buffs[current_choice_buffs[1]][1])
  add_debuff_modifier(debuffs[current_choice_debuffs[1]][1])
 elseif selection == 1 then
  add_buff_modifier(buffs[current_choice_buffs[2]][1])
  add_debuff_modifier(debuffs[current_choice_debuffs[2]][1]) 
 elseif selection == 2 then
  add_buff_modifier(buffs[current_choice_buffs[3]][1])
  add_debuff_modifier(debuffs[current_choice_debuffs[3]][1]) 
 end
 clear_choices()
end

function update_titlescreen()
 if btnp(❎) then
  game_screen = 1
  game_map=flr(rnd(2))
  reset_player()
  reset_enemies()
  reset_game_time()
  spawn_player_in_map()
 end
end

function update_results_menu()
 if btnp(❎) then
  game_screen = 1
  game_map=flr(rnd(2))
  if win == 0 then
   reset_player()
   reset_enemies()
  end
  reset_game_time()
  reset_pickups()
  spawn_player_in_map()
  --next game, but in this case
  --another random stage unless
  --we add
 end
end

function draw_titlescreen()
 map(112,0)
 print("\#9press ❎ to play",30,80,0)
end

function draw_choice_menu()
 --map(112,48)
 map()
 for s=1,4 do
  if s == selection then
   selected_option[s] = 9
  else
   selected_option[s] = 8
  end
  if (player.money-selection_costs[selection])<0 then
   print("\#2you cannot afford this!",1*8,1*8,8)  
  end
 end
 --if selection == 1, option 1
 -- highlighted
 -- other 3 are not
 print("\#7choice: press ❎ to select",0,0,8)
 
 print("\#5"..buffs[current_choice_buffs[1]][2]
 					.."\n\n\#2"..debuffs[current_choice_debuffs[1]][2],1*8,2*8,selected_option[1])
 print("\#2$".. selection_costs[1],13*8,2*8,selected_option[1])
 
 print("\#5"..buffs[current_choice_buffs[2]][2]
      .."\n\n\#2"..debuffs[current_choice_debuffs[2]][2],1*8,6*8,selected_option[2])
 print("\#2$".. selection_costs[2],13*8,6*8,selected_option[2])
 
 print("\#5"..buffs[current_choice_buffs[3]][2]
      .."\n\n\#2"..debuffs[current_choice_debuffs[3]][2],1*8,10*8,selected_option[3])
 print("\#2$".. selection_costs[3],13*8,10*8,selected_option[3])
 
 print("\#2money:\n$"..player.money,1*8,14*8,9)
 print("\#2skip",11*8,14*8,selected_option[4])
end

function draw_results_menu()
 map(112,48)
 print("results")
 
 if win == 0 then
  print("\#2you did not survive your shift",1*8,1*8,8)
  print("\#2press ❎ \nfor \nnew run",11*8,13*8,8) 
 elseif win == 1 then
  print("\#9you survived your shift!",1*8,1*8,8)
  print("\#2press ❎ \nfor another\nshift",10*8,13*8,8)
 end
 
 print("\#2zombie kills:",1*8,2*8,8)
 print("\#2".. player.zombie_kills,13*8,2*8,8)
 
 print("\#2customer checkouts:",1*8,6*8,8)
 print("\#2".. player.customer_checkouts,13*8,6*8,8)
 
 print("\#2final score:",1*8,10*8,8)
 print("\#2".. player.score,13*8,10*8,8)
 
end


function spawn_player_in_map()
 if game_map==0 then
  player.x = 7*8
  player.y = 13*8
 elseif game_map==1 then
  player.x = 24*8
  player.y = 10*8
	end
end


-->8
-- drop on ground from zombie
-- if player picks up, go to
-- screen 2 (choice)
function init_pickups()
 pickups={}
end

function update_pickups()
 for p in all(pickups) do
  if abs(player.x-p.x)<4 and abs(player.y-p.y)<4 then
   if p.pickup_type==0 and player.current_health<player.max_health then
    player.current_health+=1
    del(pickups,p)
   elseif p.pickup_type==1 then
    player.money+=(flr(rnd(4))+1)
    del(pickups,p)
   elseif p.pickup_type==2 then
    clear_choices()
    get_choice_options()
    game_screen=2
    del(pickups,p)
   end   
  end
 end
end

function draw_pickups()
 for p in all(pickups) do
		spr(48+p.pickup_type,p.x,p.y)
	end
end

function spawn_pickup(object)
 local pickup_type = flr(rnd(3))
  --type 0 --> heal
  --type 1 --> money
  --type 2 --> upgrade
 add(pickups,{
 x=object.x,
 y=object.y,
 pickup_type=pickup_type
 })
end

function reset_pickups()
 pickups={}
end
-->8
function init_customers()
 customers={}
 
 customer_spawn_timer = 0
end

function update_customers()
 spawn_customers()
 for c in all(customers) do
  move_customers(c)
 end
end

function draw_customers()
 for c in all(customers) do
  spr(38,c.x,c.y)
 end
end

function move_customers(c)
 local lx = c.x
 local ly = c.y
 
 --3 movement modes
 --0. spawned in, go to rand loc
 --1. wait, then go to a checkout
 --2. go to door and despawn
 if c.at_checkout==0 then
	 for e in all(enemies) do
			if c.hit_tick==0 and distance_check(c,e)<4 then
			 c.zombify_time-=1
			 c.hit_tick=1
			end
		end
	end
	if c.zombify_time<=0 then
	  local max_health=(rnd(10)+5)*enemy_max_health_mult
 	 local e = add(enemies,{
 	 x=c.x,
 	 y=c.y,
 	 max_health=max_health,
 	 current_health=max_health,
 	 movement=0,
 	 swap=1,
 	 counter=1,
 	 enemy_angle=0,
 	 enemy_dy=0,
 	 enemy_dx=0,
 	 spawned=0,
 	 speed=enemy_speed,
 	 target_x=0,
 	 target_y=0
 	 })
 	 if game_map == 0 then
	   e.target_x = (rnd(14)+1)*8	  
	  elseif game_map == 1 then
	   e.target_x = (rnd(14)+24)*8
	  end
	   e.target_y = (rnd(14)+1)*8
	 del(customers,c)
	end
	c.hit_tick=0
	
 if c.movement == 0 then
 	if c.arrived == 0 then
			c.customer_angle=atan2(c.target_x-c.x, c.target_y-c.y)
  	c.customer_dy=sin(c.customer_angle)*c.speed
			c.customer_dx=cos(c.customer_angle)*c.speed
		
		 check_x_collision(c,c.customer_dx)
   check_y_collision(c,c.customer_dy)
  end
		if(abs(c.target_x-c.x)<7) then
		 if(abs(c.target_y-c.y)<7) then
		  c.shop_cnt-=1
		  c.arrived=1
		  if c.shop_cnt <=0 then
		   customer_to_checkout(c)
		   c.movement=1
		   c.arrived=0
		   c.shop_cnt=c.shop_delay
		  end
		 end
		end
	elseif c.movement == 1 then
	 if c.at_checkout==0 then
	  if c.arrived == 0 then
			 c.customer_angle=atan2(c.target_x-c.x, c.target_y-c.y)
		  c.customer_dy=sin(c.customer_angle)*c.speed
				c.customer_dx=cos(c.customer_angle)*c.speed
			 
			 check_x_collision(c,c.customer_dx)
		  check_y_collision(c,c.customer_dy)
		  
		  if(abs(c.target_x-c.x)<7) then
				 if(abs(c.target_y-c.y)<7) then
				  c.at_checkout=1
				  c.arrived = 1
				  c.shop_cnt=c.shop_delay
				 end
				end
			end
		else
		 checking_out(c)
		 if c.checked_out==1 then
		  c.at_checkout=0
		  c.arrived=0
		  customer_leave(c)
		  c.movement=2
		  c.shop_cnt=c.shop_delay
		 end
		end
		elseif c.movement == 2 then
			if c.arrived == 0 then
			 c.customer_angle=atan2(c.target_x-c.x, c.target_y-c.y)
		  c.customer_dy=sin(c.customer_angle)*c.speed
				c.customer_dx=cos(c.customer_angle)*c.speed
				
				check_x_collision(c,c.customer_dx)
		  check_y_collision(c,c.customer_dy)
	  end
  if(abs(c.target_x-c.x)<7) then
		 if(abs(c.target_y-c.y)<7) then
		  c.shop_delay-=10
		  c.arrived=1
		  if c.shop_delay <=0 then
		   del(customers,c)
		  end
		 end
		end
	end
	if c.at_checkout==0 and c.movement != 3 then
		local new_dist = abs(c.target_x-c.x)+abs(c.target_y-c.y)
		local old_dist = abs(c.target_x-lx)+abs(c.target_y-ly)
		if (abs(c.x-lx)<0.1 and abs(c.y-ly)<0.1) or (new_dist>(old_dist-0.05)) then
		 c.stuck +=1
		else
		 c.stuck = 0
		end
		if c.stuck>=50 then
		 c.stuck = 0
		 if c.movement==1 or c.movement==0 then
		  customer_to_checkout(c)
		  c.movement=1
		  c.arrived=0
		  if rnd(1)<0.5 then
				 if game_map == 0 then
				  c.target_x = (rnd(14)+1)*8	  
				 elseif game_map == 1 then
				  c.target_x = (rnd(14)+24)*8
				 end 
				 c.target_y = (rnd(14)+1)*8
				 c.movement=0
				end
		 else
		  del(customers,c)
		 end
		end
	end
end

function spawn_customers()
 local zombify_time = 0
 local customer_speed = 0
 local shop_delay = 0
 if customer_spawn_timer<=0 and #customers < 10 then
  zombify_time=rnd(90)+90
  customer_speed=(rnd(10)/20)+0.6
 	shop_delay = rnd(100)+50
 	add(customers,{
 	x=0,
 	y=0,
 	zombify_time=zombify_time,
 	movement=0,
 	customer_angle=0,
 	customer_dy=0,
 	customer_dx=0,
 	spawned=0,
 	speed=customer_speed,
 	shop_delay=shop_delay,
 	shop_cnt=shop_delay,
 	at_checkout=0,
 	checked_out=0,
 	target_x=0,
 	target_y=0,
 	stuck=0,
 	arrived=0,
 	hit_tick=0,
 	cust_barw=0
 	})
  for c in all(customers) do
 	 spawn_and_set_dest(c)
  end
  customer_spawn_timer = rnd(20)+14  
 end
 customer_spawn_timer-=0.1
end

function customer_to_checkout(c)
 if game_map == 0 then
  c.target_x = 7*8
  c.target_y = 11*8
 elseif game_map == 1 then
  if rnd(1) <0.5 then
   c.target_x = 24*8
  else
   c.target_x = 36*8
  end
  c.target_y = 8*8
 end
end

function customer_leave(c)
 if game_map==0 then
 	 c.target_x=(rnd(4)+5)*8
 	 c.target_y=1*8
 	elseif game_map==1 then
 	 c.target_y=(rnd(2)+6)*8
 	 if rnd(1)<0.5 then
 	  c.target_x=24*8
 	 else
 	  c.target_x=37*8
 	 end --set y on map 1
 	end --figure out map 0 vs 1
end

function checking_out(c)
 if distance_check(player,c)<20 then
  if btn(🅾️) and c.checked_out == 0 then
   c.shop_cnt-=player.checkout_speed
  end
  if c.shop_cnt<=0 then
   c.checked_out = 1
   player.score+=100
   player.customer_checkouts+=1
   player.money+=flr(rnd(30)+5)
  end
 end
end
__gfx__
00000000044444400444444004444440044444400444444004444440000550000005500000000000000000000000000000000000000000005445599544444444
00000000471ff174471ff174471ff174471ff174471ff174471ff1740005500000055000000000000000000000000000000000000000000049449a9944444444
00700700f71ff17ff71ff17ff71ff17ff71ff17ff71ff17ff71ff17f00d5d000000d5d0000000000000000000000000000000000000000005445599544444444
00077000ffffffffffffffffffffffffffffffffffffffffffffffff00d5d000000d5d0000099000000cc0000000000000000000000000006666666644444444
000770000037730000377300003773000037730000377300003773000005d000000d500000099000000cc0000000000000000000000000006666666644444444
00700700003333000033330f0033330f00333300f03333000033330f0005d000000d500000000000000000000000000000000000000000001c55e85544444444
00000000f03bb30ff03bb300f03bb300f03bb30f003bb30ff03bb300000dd000000dd0000000000000000000000000000000000000000000c1c58e8544444444
000000000050050000500d0000d005000050050000500d0000d00500000000000000000000000000000000000000000000000000000000005c1558e544444444
5dd666dd5566661000555555555555555555550051666155644b4665888869995ccccccc5666d666555555556666666560070076e22663b34444455544444444
5dd666dd566666c605666616562222656aaaaa50711111654b399465555569495c11111c5070d7006070070670060705670070062e26633b47775bb544444444
566ddd66566666c65661614162e22e26aaaaaaa5d1ccc16549939465888869995ccccccc50076070600700760706007560700706222664554555555544844444
566ddd66566666165614161662e22e26a0666aa57c666c654939b4656666666656666666500060076000700600767005dd66666655566aa54565655445554444
566ddd66561666165661666662e22e269a666aa5dc666c654999946588588666566cc6cc57006700666666dd0006070567007006888665aa4556555446564444
5dd666dd561111105616661665222256a0666aa57111116564444665688588665661161150706070600700767006007560700706c5c665884565654444544444
5dd666dd56c666665141614166522566aaaaaaa5d16161656666665056885885056cc6cc5007600767007006070d000560070076c5c668884555554444544444
555555555566666656166616665555666aaaaa65716661555555550055555555005555555666666660700706666d666555555555c5c668834444444444444444
0550000005500000055000000000000000777700000000000ffffff0000000000000000000000000000000000000000000000000000000000000000000000000
511b3115511b3115511b3115000000000757757000000000ff1ff1ff000000000000000000000000000000000000000000000000000000000000000000000000
3183b81b3183b81b3183b81b008ee8000757757000000000ff1ff1ff000000000000000000000000000000000000000000000000000000000000000000000000
bb3333b3bb3333b3bb3333b308e8828006777760000070000ffffff0000000000000000000000000000000000000000000000000000000000000000000000000
0022b3000022b3000022b300002288000082b3000008700000999900000000000000000000000000000000000000000000000000000000000000000000000000
00282300302823000028230300288300002823000028e30000999900000000000000000000000000000000000000000000000000000000000000000000000000
301111030011110330111100301111033011110300111100f011110f000000000000000000000000000000000000000000000000000000000000000000000000
0030010000b003000030010000300100003001000030010000100100000000000000000000000000000000000000000000000000000000000000000000000000
00000000044404400000300000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000004444000003b30000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
0088088000099000003bbb3000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
0877888800aaaa0003bbbbb300000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
087888880a4a44400003b30000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
0088888044aaaa440003b30000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00088800044a44a00003b30000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
0000800000aaaa000003330000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000008880880880888880888880888880008000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000008880880880888880888880888880008000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000882220880880228220882220228220008000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000888880888880208200888200208200008000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000888880888880008000888000008000008000000000000000
00000000000888000888880008880880880888880000000008880888880000000000000000000000222880882880008000882000008000002000000000000000
00000000000888000888880008880880880888880000000008880888880000000000000000000000888220880880888880880000008000008000000000000000
00000000000882880228220882220880880228220000000882880882220000000000000000000000888200880880888880880000008000008000000000000000
00000000000880880208200882000888880208000000000880880888000000000000000000000000222000220220222220220000002000002000000000000000
00000000000880880008000880000888880008000000000880880888000000000000000000000000200000200200020000200000000000002000000000000000
00000000000880880008000880880882880008000000000880880882000000000000000000000000000000000000000000000000000000000000000000000000
00000000000880880888880888880880880008000000000888220882000000000000000000000000000000000000000000000000000000000000000000000000
00000000000880880888880888880880880008000000000888200880000000000000000000000000000000000000000000000000000000000000000000000000
00000000000220220222220222220220220002000000000222000220000000000000000000000000000000000000000000000000000000000000000000000000
00000000000200000000000020000200200002000000000200000200000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
08888808808808888800000008880008888800088808808808888800000000001111111122222222000000000000000000000000000000000000000000000000
08888808808808888800000008880008888800088808808808888800000000001111111122222222000000000000000000000000000000000000000000000000
02282208808808822200000008828802282208822208808802282200000000001111111122222222000000000000000000000000000000000000000000000000
02082008888808882000000008808802082008820008888802082000000000001111111122222222000000000000000000000000000000000000000000000000
00080008888808880000000008808800080008800008888800080000000000001111111122222222000000000000000000000000000000000000000000000000
00080008828808820000000008808800080008808808828800080000000000001111111122222222000000000000000000000000000000000000000000000000
00080008808808888800000008808808888808888808828800080000000000001111111122222222000000000000000000000000000000000000000000000000
00080008808808888800000008808808888808888808808800080000000000001111111122222222000000000000000000000000000000000000000000000000
00020002202202222200000002202202222202222202202200020000000000000000000000000000000000000000000000000000000000000000000000000000
00000002002002000000000002002002020000200002002000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
72000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
01010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101
01010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101
01010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101
01010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101
01010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101
01010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101
01010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101
01010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101
01010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101
01010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101
01010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101
01010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101
01010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101
01010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101
01010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101
01010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101
01010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101
01010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101
01010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101
01010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101
01010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101
01010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101
01010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101
01010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101
01010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101
01010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101
01010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101
01010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101
01010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101
01010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010186868686868686868686868686868686
01010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101
01010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010186868686868686868686868686868686
01010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101
01010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010186868686868686868686868686868686
01010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101
01010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010186868686868686868686868686868686
01010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101
01010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010186868686868686868686868686868686
01010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101
01010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010186868686868686868686868686868686
01010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101
01010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010186868686868686868686868686868686
01010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101
01010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010186868686868686868686868686868686
01010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101
01010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010186868686868686868686868686868686
01010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101
01010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010186868686868686868686868686868686
01010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101
01010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010186868686868686868686868686868686
01010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101
01010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010186868686868686868686868686868686
01010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101
01010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010186868686868686868686868686868686
01010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101
01010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010186868686868686868686868686868686
01010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101
01010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010186868686868686868686868686868686
01010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101
01010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010186868686868686868686868686868686
__label__
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000888800000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000088888888000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000888888888800000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000008878888888880000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000888800088788888888888000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000008888880088888888888888888880000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000008888880088888888888888888888800000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000088888888088888888888888888888880000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000088888888088888888888888888888880000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000088888888888888888888888888888800000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000008888888888888888888888888880000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000008888888888888888888888888800000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000888888888888888888888888880000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000888888888888888888888880000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000888888888888888888888880000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000088888888888888888888888880000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000888888888888888888888888800000000000088e800000888e8880000888e80088008880088e8888000000000000088e880088888880000000000000
000000088888888888888888888888888880000000000888800000888888800008888800880088e008888888000000000000088888008e888880000000000000
00000088888888888888888888888888888800000000088228880022882220088222220088008880022882220000000000088008880088222220000000000000
00000088888888888888888888888888888800000000088008880020880200088022000088008880000880200000000000088008880088000200000000000000
00000088888888888888888888888888822000000000088008880000e80000088020000088e888800008800000000000000880088e0088880000000000000000
00000028888882028888888888202222200000000000088008880000880000088000000088888880000880000000000000088008880088880000000000000000
000000028888200022888888220000000000000000000880088800008800000e80000000888888800008e00000000000000880088800e8880000000000000000
00000000288200000022222200000000000000000000088008880000880000088008880088228e800008800000000000000e8008880088220000000000000000
00000000022000000000000000000000000000000000088008880000880000088008e80088028880000880000000000000088008880088200000000000000000
00000000000000000000000000000000000000000000088008880088888880088888880088008880000880000000000000088882220088000000000000000000
000000000000000000000000000000000000000000000880088800888e8880088888880088008880000880000000000000088880200088000000000000000000
00000000000000000000000000000000000000000000022002220022222220022222220022002220000220000000000000022220000022000000000000000000
00000000000000000000000000000000000000000000002000200000002020000000200020000020000200000000000000020200000020000000000000000000
000000088e88880088008880088888e80000000000088880000088888880000888880088008880088e8888000000000000020000000020000000000000000000
000000088888880088008e800888888800000000000e88800000888e888000088888008800888008888888000000000000020000000000000000000000000000
00000002288222008800888008822222000000000008822888002288222008822222008800888002288222000000000000000000000000000000000000000000
00000000288200008800888008800020000000000008802888002088020008802000008800888000288002000000000000000000000000000000000000000000
0000000008800000888e8880088880000000000000088008880000880000088000000088888e8000088000000000000000000000000000000000000000000000
000000000880000088888880088e800000000000000880088800008800000e80000000888888800008e000000000000000000000000000000000000000000000
000000000880000088888e80088880000000000000088008e800008800000880000000e888888000088000000000000000000000000000000000000000000000
000000000880000088228880088220000000000000088008880000e8000008800888008822888000088000000000000000000000000888888888000000000000
0000000008e00000880288800880200000000000000e800888000088000008800888008802888000088000000000000000000000088888888888880000000000
0000000008800000880088e0088888880000000000088008880088888880088888e8008800888000088000000000000000000008888888888888888800000000
0000000008800000880088800888e888000000000008800888008888888008888888008800888000088000000000000000000088888888888888888880000000
00000000022000002200222002222222000000000002200222002222222002222222002200222000022000000000000000088888888888888888888888000000
00000000002000000200020000000220000000000000200020000220000000200000000200002000002000000000000088888888888888888888888888000000
00000000000000000000000000000020000000000000000000000200000000000000000000000000000000000000000888888888888888888888888888000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000008888888888888888888888888888000000
00000000000000000000000000000000000000000000088888008800888008888888008888888008888888000000088887888888888888888888888880000000
000000000000000000000000000000000000000000000888880088008880088e888800888e88800888e888000000888877888888888888888888888800000000
000000000000000000000000000000000000000000088222220088008e8002288222008822222002288222000000888788888888888888888888880000000000
00000000000000000000000000000000000000000008802000008800888002088020008800200002088020000008888888888888888888888888000000000000
0000000000000000000000000000000000000000000e88e888008888888000088000008888000000088000000008888888888888888888888000000000000000
0000000000000000000000000000000000000000000888888800e888888000088000008e88000000088000000008888888888888888888888000000000000000
000000000000000000000000000000000000000000088888e8008888888000088000008888000000088000000008888888888888888888888000000000000000
000000000000000000000000000000000000000000022228880088228e8000088000008822000000088000000000888888888888888888880000000000000000
00000000000000000000000000000000000000000000020888008800888000088000008820000000088000000000888888888888888888888888000000000000
000000000000000000000000000000000000000000088882220088008880088e8888008800000000088000000000088888888888888888888888880000000000
00000000000000000000000000000000000000000008e88020008800888008888888008800000000088000000088888888888888888888888888888000000000
00000000000000000000000000000000000000000002222000002200222002222222002200000000022000008888888888888888888888888888888800000000
00000000000000000000000000000000000000000000020000000200002000000220000200000000020000088888888888888888822888888888888880000000
00000000000000000000000000000000000000000000000000000000000000000020000000000000000000088888888888222222200288888888888880000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000888888888888200000000288888888888820000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000888888888888200000000028888888888200000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000288888888888200000000002888888882000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000028888888882000000000000228888220000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000028888888882000000000000002222000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000002288888220000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000022222000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
99999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999
99999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999
99999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999
99999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999
aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa
99999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999
99999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999
99999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999
99999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999
99999999999999999998888889999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999
99999999999999998888888888889999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999
99999999999999888888888888888899999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999
99999999999998888888888888888889999999990009000009000009009009999999990009009009000009999999999999999999999999999999999999999999
99999999999988887888888888888888999999990009000009000009009009999999990009009009000009999999999999999999999999999999999999999999
99999999999888878888888888888888899999009999990999009009009009999999009009009009990999999999999998888899999999999999999999999999
99999999999888888888888888888888899999000009990999000009000009999999009009009009990999999999999888888888999999999999999999999999
99999999998888888888888888888888889999000009990999000009000009999999009009009009990999999999988888888888889999999999999999999999
99999999998888888888888888888888889999999009990999009009999009999999009009009009990999999999888888888888888999999999999999999999
99999999998888888888888888888888889999000999990999009009000009999999000999990009990999888888888888888888888899999999999999999999
99999999998888888888888888888888889999000999990999009009000009999999000999990009990988888888888888888888888899999999999999999999
99999999992888888888888888888888889999999999999999999999999999999999999999999999998888888888888888888888888889999999999999999999
99999999999288888888888888888888899999999999999999999999999999999999999999999999988888888888888888888888888888999999999999999999
99999999999288888888888888888888899999999999999999999999999999999999999999999999888878888888888888888888888888999999999999999999
99999999999928888888888888888888999999999999999999999999999999999999999999999999888888888888888888888888888888999999999999999999
99999999999992888888888888888889999999999999999999999999999999999999999999999998888788888888888888888888888888899999999999999999
aaaaaaaaaaaaaa22288888888888888888aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa88888888888888888888888888888888aaaaaaaaaaaaaaaaa
99999999999999992228888888888888888899999999999999999999999999999999999999999998888888888888888888888888888888899999999999999999
99999999999999999992222888888888888889999999999999999999999999999999999999999998888888888888888888888888888888899999999999999999
99999999999999999999992288888888888888999999999999999999999999999999999999999992888888888888888888888888888888899999999999999999
99999999999999999999992888888888888888899999999999999999999999999999999999999999288888888888888888888888888888899999999999999999
00000000000000000000002888888888888888200000000000000000000000000000000000000000288888888888888888888888888888800000000000000000
00000000000000000000000288888888888882200000000000000000000000000000000000000000028888888888888888888888888888800000000000000000
00000000000000000000000028888888888822000000000000000000000000000000000000000000002288888888888888888888888888800000000000000000
00000000000000000000000002288888882220000000000000000000000000000000000000000000000022888888888888888888888888000000000000000000
00000000000000000000000000022228222000000000000000000000000000000000000000000000000000222888888888888888888882000000000000000000
00000000000000000000000000000022200000000000000000000000000000000000000000000000000000002288888888888888888882000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000028888888888888888820000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000002888888888888888200000000000000000000
00000000bbbbbbbbbbbbbbbb00000000000000000000000000000000000000000000000000000000000000000002288888888888888200000000000000000000
0000000b3333bbbbbbbb333b00000000000000000000000000000000000000000000000000000000000000000000228888888888882000000000000000000000
0000000b333333bbbbb3333bb0000000000000000000bbb00000000000000000000000000bbbbbbbbbb000000000022888888888220000000000000000000000
000000b3555333333bb35553bb0000000000000bbbbbb3bbb00000000000000000000bbbbb33333333bbbbbb0000000222888822000000000000000000000000
00000b3378733333333378733b000000000000bb3333b333b0000000000000000000bb3333bb3b3bbbbb333bb000000002222200000000000000000000000000
00000b3378733333333378733b00000000000bbbb33bb333bb0000000000000000bbb37777333333333bbb33bb00000000000000000000000000000000000000
0000b3337273b333333372733bb000000000b378733bbbbb3b000000000000000bb33378873333b3777777333b00000000000000000000000000000000000000
0000b333666333bb3333666333b00000000bb378733bb7873bb0000000000000bbbb337777333b37788887333bb00000000000000000000000bbbbbbb0000000
0000b333555333bbb333555333b0000000bb33757bbbb78733b000000000000bb3b33366663bbb378888773333b00000000000000000000bbb333333bb000000
0000b3333bb33bbbbb33bbb333b0000000b33b666bbbb78733bb0000000000bb3bb33333333bbb33777773bbbbbb00000000000000000bbb333333333bb00000
0000b333bbbbbbbbbbbbbbb333b000000bb3bbbbbbbbb666333b000000000bb3bb333386868683333333333bbb3b000000000000000bbb333333337733bb0000
0000b3bbb6868686868686bb33b000000b33b33333bb3333333b00000000bb33b33368868686868686833333bbbb00000000000000bb333777333788733bb000
0000bbbbb8888eee888888bbb3b000000b3686868686868683bbb0000000b333333688888888888888888333bbbbb000000000000bb33378873337887333b000
0000bbb3b8686e6e686868b3b3b000000b3868686eee686863bbb000000bb3333388888888888888888888333333b00000000000bb333378873337887333b000

__gff__
0000000000000000000000000000010100010101010101010101010101010101000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
__map__
1213131313131a1a1a1a1313131313140000000000000c121313131313131313131313131313140b0b0b0b0b0b0b10101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101040404040404040404040404040404040
111010101010101010101010101010150000000000000c111010101010101010101010101010150b0b0b0b0b0b0b10101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101040404040404040404040404040404040
111010101010101010101010101010150000000000000b111010101010101010101010101010150b0b0b0b0b0b0b10101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101040404040404040404040404040404040
1110101d10100e0e0e0e10101d1010150000000000000b1110101d10100e0e0e0e10101d1010150b0b0b0b0b0b0b10101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101040404040414243444546474040404040
1110101d10101010101010101d1010150000000000000b1110101d10101010101010101d1010150b0b0b0b0b0b0b10101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101040404040515253545556574040404040
1110101d10101010101010101d1010150000000000000b1110101d10101010101010101d1010150b0b0b0b0b0b0b10101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101040404060616263646566404040404040
1110101d10100e0e0e0e10101d1010150000000000000b1110101d10101010101010101d1010150b0b0b0b0b0b0b10101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101040404070717273747576404040404040
1110101d10101010101010101d1010150000000000000b1910101010101010101010101010101b0b0b0b0b0b0b0b101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010404040404a4b4c4d4e40404040404040
1110101d10101010101010101d1010150000000000000b1910101010101010101010101010101b0b0b0b0b0b0b0b101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010404040405a5b5c5d5e40494040404040
1110101d10100e0e0e0e10101d1010150000000000000b111e1f1010100e0e0e0e1010101e1f150b0b0b0b0b0b0b10101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101040404040404040404040404040404040
1110101d10101010101010101d1010150000000000000b111010101010101010101010101010150b0b0b0b0b0b0b10101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101040404040404040404040404040404040
1110101d10101010101010101d1010150000000000000b111010101d1010101010101d101010150b0b0b0b0b0b0b10101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101040404040404040404040404040404040
1110101d10100f1e1f0f10101d1010150000000000000b111010101d10100e0e10101d101010150b0b0b0b0b0b0b10101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101040404040404040404040404040404040
111010101010101010101010101010150000000000000b111010101010101010101010101010150b0b0b0b0b0b0b10101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101040404040404040404040404040404040
111010101010101010101010101010150000000000000b111010101010101010101010101010150b0b0b0b0b0b0b10101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101040404040404040404040404040404040
181717171717171717171717171717160000000000000b181717171717171717171717171717160b0b0b0b0b0b0b10101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101040404040404040404040404040404040
0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b10101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010
0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b10101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010
0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b10101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010
0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b10101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010
0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b10101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010
0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b10101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010
0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0a0a0a0a0a0a0a0a0a0a0a0a0a0a0a10101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010
1010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010
1010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010
1010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010
1010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010
1010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010
1010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010
1010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010
1010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010
1010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010
__sfx__
0001000000000000000000000000000000f0500000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
000100000000000000000000000000000000001b65000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
000100000000000000000000000023750000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
011000000c0430e2550e3550e255246150c0430e3550e4550c0430e3550e2550e255246150e2550e4550c0430c0430e2550e2550e355246150c0430e3550e4550c0430e3550e2550c043246150c0430e4550c043
011000000214002120021100214002120021100214002120021100214002120021100214002120021100214002120021100214002120021100214002120021100214002120021100214002120021100214002120
__music__
03 41420304

