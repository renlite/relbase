#version 110

/** scaled size and coords **/

uniform vec2 frame_size; //window_size

/** BEG: attributes size = 18 */
// Shape types: 1.0 = rectangle
//              2.0 = NOT USED
//              3.0 = glyph_atlas
/* 6 points = 2 triangles = 1 rectangle */
attribute vec2 att_vert;         // ( x | y ) for rect */     
attribute vec4 att_type;         // (shape = 1.0 | stroke_width | radius    | NOT_USED )
                                 // (shape = 3.0 | texture x    | texture y | NOT_USED )
attribute vec4 att_fill_color;   // ( R | G | B | A ) fillColor
attribute vec4 att_stroke_color; // ( R | G | B | A ) strokeColor
attribute vec4 att_rect_coords;  // ( x1[0] | x2[1] | y1[2] | y2[3] ) coords of the rect_frame
/** END: attributes size = 18 */

/** BEG: varying */
varying float shape_type;
varying float stroke_width;
varying float stroke_width_half;
varying float radius;

varying vec4  fill_color;
varying vec4  stroke_color;

varying vec4  rect_coords;
varying vec2  rect_size_half;

varying vec2 fragTexCoord;       // for glyph_atlas
/** END: varying */

vec2 get_rect_size_half(vec4 rect_coords, float stroke_width){
    vec2 rect_size_half;
    float rect_size_width  = rect_coords[1] - rect_coords[0] - stroke_width;
    float rect_size_height = rect_coords[3] - rect_coords[2] - stroke_width;
    rect_size_half = vec2(rect_size_width*0.5, rect_size_height*0.5);
    return rect_size_half;
}


void main() {
    // normalize att_vert in GPU
    gl_Position = vec4(-1.0 + att_vert.x*2.0/frame_size.x, 1.0 - att_vert.y*2.0/frame_size.y, 0, 1);
    
    fill_color = att_fill_color;
    shape_type = att_type[0];
    if (shape_type == 1.0 || shape_type == 2.0){
        stroke_width = att_type[1];
        stroke_width_half = stroke_width * 0.5;
        radius = att_type[2];

        if (stroke_width != 0.0){       
            stroke_color = att_stroke_color;
        }
        rect_coords = att_rect_coords;
        //if (radius > 0.0){
        rect_size_half = get_rect_size_half(rect_coords, stroke_width);
        //}
    } else if (shape_type == 3.0){
        fragTexCoord.x = att_type[1];
        fragTexCoord.y = att_type[2];
    }
}