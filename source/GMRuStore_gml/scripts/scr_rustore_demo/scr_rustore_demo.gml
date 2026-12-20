// What the demo draws with. Everything is drawn in a space 720 high; the width follows the window.

#macro DEMO_AUTOTEST false // the Autotest configuration turns it on for phones, which have no environment variables
#macro Autotest:DEMO_AUTOTEST true
#macro Autotest:RUSTORE_PRETEND_IN_PACKAGES true // the self-test plays the pretend store in packages. Never do this in a game for players.
#macro DEMO_H 720
#macro DEMO_BACK #f3f5f9
#macro DEMO_CARD #ffffff
#macro DEMO_TEXT #1d2733
#macro DEMO_SOFT #5b6b7d
#macro DEMO_BLUE #1a5fd2
#macro DEMO_GOOD #1b8a4b
#macro DEMO_BAD #c0392b
#macro DEMO_GREY #9aa6b4

function demo_text(_x, _y, _text, _size, _colour = DEMO_TEXT, _align = fa_left, _max = 100000)
{
    draw_set_halign(_align);
    draw_set_valign(fa_top);
    var _s = _size / string_height("A");
    _s = min(_s, _max / max(1, string_width(_text)));
    draw_text_transformed_colour(_x, _y, _text, _s, _s, 0, _colour, _colour, _colour, _colour, 1);
    draw_set_halign(fa_left);
}

/// Several lines
function demo_text_wrapped(_x, _y, _text, _size, _colour, _width)
{
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    var _s = _size / string_height("A");
    draw_text_ext_transformed_colour(_x, _y, _text, string_height("A") + 2, _width / _s, _s, _s, 0, _colour, _colour, _colour, _colour, 1);
}

function demo_card(_x, _y, _w, _h, _colour = DEMO_CARD)
{
    draw_set_colour(_colour);
    draw_roundrect_ext(_x, _y, _x + _w, _y + _h, 14, 14, false);
    draw_set_colour(c_white);
}

/// A button. Returns true in the frame it is pressed.
function demo_button(_x, _y, _w, _h, _label, _on, _strong = true)
{
    demo_card(_x, _y, _w, _h, _on ? (_strong ? DEMO_BLUE : #dfe7f5) : #e3e7ec);
    demo_text(_x + _w / 2, _y + _h / 2 - 12, _label, 24, _on ? (_strong ? c_white : DEMO_BLUE) : DEMO_GREY, fa_center, _w - 16);
    return _on && mouse_check_button_pressed(mb_left) && point_in_rectangle(device_mouse_x_to_gui(0), device_mouse_y_to_gui(0), _x, _y, _x + _w, _y + _h);
}
