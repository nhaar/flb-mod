/// FUNCTIONS

/*
Toggle boundary boxes visibility
*/
function toggle_boundary_boxes()
{
    if (global.fighting)
    {
        // this feature is not allowed in battles
        return;
    }
    if pressed_active_debug_keybind("hitboxes")
    {
        global.bboxVisible = wrap_around(global.bboxVisible + 1, 0, 2);

        // 0: none
        // 1: doors
        // 2: doors and walls
        if (global.bboxVisible == 0)
        {
            update_doors_visibility(false)
            update_walls_visibility(false)
            show_temp_message("visible: none")
        }
        else
        {
            update_doors_visibility(true)
            show_temp_message("visible: doors")
            if (global.bboxVisible == 2)
            {
                update_walls_visibility(true)
                show_temp_message("visible: doors and walls")
            }
        }
    }
}

/*
Draws the boundary boxes
*/
function draw_boundary_boxes()
{
    if (global.bboxVisible > 0)
    {
        var mainchara = get_object_implicit_chapter("obj_mainchara")
        var chaseenemy = get_object_implicit_chapter("obj_chaseenemy")
        var interactable_object = get_object_implicit_chapter("obj_interactable")
        var solid_block = get_object_implicit_chapter("obj_solidblock")
        var plat_player = get_object_implicit_chapter("obj_plat_player")
        var plat_floor = get_object_implicit_chapter("obj_plat_floor")
        var sblock = noone

        // platforming hitboxes
        // look in main.csx for destructibles and enemies
        if (i_ex(plat_player))
        {
            draw_set_color(c_aqua)
            draw_rectangle_in_instance(plat_player)

            /* removed for now, it's a little annoying to look at
            if (instance_exists(obj_plat_hbx))
                draw_rectangle_in_instance(obj_plat_hbx)
            */

            if (global.bboxVisible == 2)
            {
                with (plat_floor)
                {
                    var block_number = instance_number(plat_floor)
                    for (var i = 0; i < block_number; i++)
                    {
                        draw_set_color(c_blue)
                        sblock = instance_find(plat_floor, i)

                        with (obj_plat_follower)
                        {
                            if (sblock == platform)
                            {
                                if (sprite_index == spr_plat_ralsei_hanging_torso || sprite_index == spr_plat_ralsei_falling)
                                    draw_set_color(c_aqua)
                                else
                                    sblock = noone
                                break
                            }
                        }

                        if (sblock != noone)
                            draw_rectangle_in_instance(sblock)
                    }
                }

                for (var i = 0; i < global.plat_boundary_objs_len; i++)
                {
                    with (ds_list_find_value(global.plat_boundary_objs, i))
                    {
                        if (visible)
                        {
                            draw_set_color((string_pos("_enm_", object_get_name(object_index)) != 0) ? c_red : c_blue)
                            draw_rectangle_in_instance(id)
                        }
                    }
                }

                draw_set_color(c_purple)
                with (obj_platswap_statue)
                {
                    if (visible)
                        draw_rectangle_in_instance(id)
                }
            }
        }
        else if i_ex(mainchara)
        {
            // signal wrong warp state in ch2+
            if (global.chapter >= 2 && mainchara.roomenterfreezeend == 0)
            {
                draw_set_color(c_red)
            }
            else
            {
                draw_set_color(c_aqua)
            }
            draw_rectangle_in_instance(mainchara)
            // change color of rectangle on the speed status
            // running
            if (variable_instance_exists(mainchara, "runmove") && mainchara.runmove)
            {
                // top speed (in dark world)
                if (mainchara.wspeed == 9)
                {
                    draw_set_color(c_lime)
                }
                else
                {
                    draw_set_color(c_yellow)
                }
            }
            else
            {
                draw_set_color(c_red)
            }
            draw_rectangle(mainchara.x, mainchara.y, mainchara.x + 2, mainchara.y + 2, false)

            if (global.bboxVisible == 2)
            {
                draw_set_color(c_red)
                // drawing around every overworld enemy
                draw_rectangle_in_every_instance(chaseenemy)
                draw_set_color(c_purple)
                // drawing around every visible interactable object
                with (interactable_object)
                {
                    if (visible)
                        draw_rectangle_in_instance(id)
                }
                draw_set_color(c_blue)
                if i_ex(solid_block)
                {
                    var block_number = instance_number(solid_block)
                    for (var i = 0; i < block_number; i++)
                    {
                        sblock = instance_find(solid_block, i)
                        var forbidden_objects = create_array
                        (
                            get_object_implicit_chapter("obj_sur_dark"),
                            get_object_implicit_chapter("obj_sur"),
                            get_object_implicit_chapter("obj_sul"),
                            get_object_implicit_chapter("obj_sdr"),
                            get_object_implicit_chapter("obj_sdl_dark"),
                            get_object_implicit_chapter("obj_sdl")
                        )
                        var do_draw = true
                        var forbidden_length = array_length(forbidden_objects)
                        for (var j = 0; j < forbidden_length; j++)
                        {
                            if (sblock.object_index == forbidden_objects[j])
                            {
                                do_draw = false
                                break
                            }
                        }
                        if do_draw
                        {
                            draw_rectangle_in_instance(sblock)
                        }
                    }
                }
            }
        }
    }
}

/*
Draws a rectangle around an instance

instance (Object Instance): the instance to draw the rectangle around
*/
function draw_rectangle_in_instance(instance)
{
    draw_rectangle(instance.bbox_left, instance.bbox_top, instance.bbox_right, instance.bbox_bottom, true)
}

/*
Draws a rectangle in every instance of an object

object (Object Asset): the object to draw the rectangle around
*/
function draw_rectangle_in_every_instance(object)
{
    var total = instance_number(object)
    for (var i = 0; i < total; i++)
    {
        draw_rectangle_in_instance(instance_find(object, i))
    }
}

/*
Sets all objects given from the array to the given visibility

objects (Array): the array of objects to set the visibility
is_visible (Boolean): the visibility to set
*/
function update_objects_visibility(objects, is_visible)
{
    var total = array_length(objects)
    for (var i = 0; i < total; i++)
    {
        var object = objects[i]
        object_set_visible(object, is_visible)
        if i_ex(object)
        {
            object.visible = is_visible
        }
    }
}

/*
Updates the visibility of the doors

is_visible (Boolean): the visibility to set
*/
function update_doors_visibility(is_visible)
{
    var doors = create_array
    (
        get_object_implicit_chapter("obj_doorAny"),
        get_object_implicit_chapter("obj_doorA"),
        get_object_implicit_chapter("obj_doorB"),
        get_object_implicit_chapter("obj_doorC"),
        get_object_implicit_chapter("obj_doorD"),
        get_object_implicit_chapter("obj_doorA_musfade"),
        get_object_implicit_chapter("obj_doorB_musfade"),
        get_object_implicit_chapter("obj_doorC_musfade"),
        get_object_implicit_chapter("obj_doorD_musfade"),
        get_object_implicit_chapter("obj_doorE"),
        get_object_implicit_chapter("obj_doorF"),
        get_object_implicit_chapter("obj_doorX"),
        get_object_implicit_chapter("obj_doorW"),
        get_object_implicit_chapter("obj_doorX_musfade"),
        get_object_implicit_chapter("obj_doorw_musfade"),
        get_object_implicit_chapter("obj_doorAnyHorz"),
        get_object_implicit_chapter("obj_doorAnyModespecific"),
        get_object_implicit_chapter("obj_doorAnyVert")
    )
    update_objects_visibility(doors, is_visible)
}

/*
Updates the visibility of the walls

is_visible (Boolean): the visibility to set
*/
function update_walls_visibility(is_visible)
{
    var walls;

#if !CH1 && !CH2 && !CH3 && !CH4
    if (instance_exists(obj_plat_player) || object_index == obj_platswap)
#else
    if (false)
#endif
    {
        walls = create_array
        (
            get_object_implicit_chapter("obj_plat_slope"),
            get_object_implicit_chapter("obj_plat_slope_runner"),
            get_object_implicit_chapter("obj_plat_zipline")
        )
    }
    else
    {
        walls = create_array
        (
            get_object_implicit_chapter("obj_sur_dark"),
            get_object_implicit_chapter("obj_sur"),
            get_object_implicit_chapter("obj_sul"),
            get_object_implicit_chapter("obj_sdr"),
            get_object_implicit_chapter("obj_sdl_dark"),
            get_object_implicit_chapter("obj_sdl")
        );
    }
    update_objects_visibility(walls, is_visible)   
}