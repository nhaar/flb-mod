/// PATCH .ignore if CH1 || CH2 || CH3 || CH4

/// AFTER
if (transition_time == 0)
{
/// CODE
    update_walls_visibility(false);
/// END

/// APPEND
if (transition_time == 0 && global.bboxVisible == 2)
    update_walls_visibility(true);
/// END