M118 Use SET_PARAM SCALE=20 to set pattern rings 20mm apart
M118               SCALE_E=.07 to set extrusion scale
SET_PARAM SCALE=25 SCALE_E=1

PRINT_START ; EXTRUDER_TEMP=230  ; standard heat up, home, wipe nozzle for tetra

;SET_GCODE_VARIABLE MACRO=USER_VARS VARIABLE=target_de VALUE=0.063 ; mm extrusion/mm movement
;SET_GCODE_VARIABLE MACRO=USER_VARS VARIABLE=target_dr VALUE=20

G92 E0 ; set current extruder position to 0
M83 ; relative position extrusion mode
G92 E0 ; set current extruder position to 0

; For max_extrude_cross_section 1.0, max E is roughly 4mm / 10mm of movement.
; To get a .6mm wide line at height 0.25mm needs 6.24 extrusion per 100mm line
; r=60mm quarter arc, 94mm, ~ 5.88
;   40                       ~ 3.92 ...
;   10                       ~ 1.96
; 10 mm line, ~ .624


;G0 Y63 Z3 F3000 E4
;G1 Z.1 F1000 ; purge a little
;G0 Y60 ; wipe

; quadrant II, try .6mm line at .25 height
G0 Z0.25  ; set Z 
SCALED_CMD CMD=G3 X=-3 Y=0 I=0 J=-3 E=6 ; CCW
SCALED_CMD CMD=G1 X=-2 E=1
SCALED_CMD CMD=G2 X=0 Y=2 I=2 J=0 E=4
SCALED_CMD CMD=G1 Y=1 E=1
SCALED_CMD CMD=G3 X=-1 Y=0 I=0 J=-1 E=2
SCALED_CMD CMD=G1 X=0 E=1

SCALED_CMD CMD=G1 Y=1 E=1 F=2000
SCALED_CMD CMD=G2 X=1 Y=0 I=0 J=-1 E=2
SCALED_CMD CMD=G1 X=2 E=1
SCALED_CMD CMD=G3 X=0 Y=2 I=-2 J=0 E=4
SCALED_CMD CMD=G1 X=0 Y=3 E=1
SCALED_CMD CMD=G2 X=3 Y=0 I=0 J=-3 E=6

SCALED_CMD CMD=G1 Z=8 E=-2
SCALED_CMD CMD=G1 X=-3 Y=0 E=-1 F=6000
SCALED_CMD CMD=G1 Z=1 E=4
G0 Z.2 F1000

SCALED_CMD CMD=G3 X=0 Y=-3 I=3 J=0 F=3000 E=6
SCALED_CMD CMD=G1 Y=-2 E=1
SCALED_CMD CMD=G2 X=-2 Y=0 I=0 J=2 E=4
SCALED_CMD CMD=G1 X=-1 E=1
SCALED_CMD CMD=G3 X=0 Y=-1 I=1 J=0 E=2
SCALED_CMD CMD=G1 Y=0 E=1

SCALED_CMD CMD=G1 X=1 F=4000 E=1
SCALED_CMD CMD=G2 X=0 Y=-1 I=-1 J=0 E=2
SCALED_CMD CMD=G1 X=0 Y=-2 E=1
SCALED_CMD CMD=G3 X=2 Y=0 I=0 J=2 E=4
SCALED_CMD CMD=G1 X=3 E=1
SCALED_CMD CMD=G2 X=0 Y=-3 I=-3 J=0 E=6

PRINT_DONE
