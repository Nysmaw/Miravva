shader_type spatial;
render_mode unshaded,cull_disabled;
#include "vent.gdshaderinc"
void vertex(){
 if(COLOR.r>.5) VERTEX.xz+=vec2(.068,.023)*souffle(VERTEX.xz,TIME);
}
void fragment(){ALBEDO=COLOR.rgb;}
