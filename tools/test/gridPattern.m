% print out partial gcode to print a grid pattern
function gridPattern(R=65,d=10,x0=0,y0=0)
    
    % For max_extrude_cross_section 1.0, max E is roughly 4mm / 10mm of movement.
    % To get a .6mm wide line at height 0.25mm needs 6.24 extrusion per 100mm line
    de=0.07;
    n = floor(R/d);  % number of grids per side 
    sgn = -1;
    fprintf(1,'G0 X-%d Y%d Z.2 E3 F6000\n',R+x0,y0);
    for k=-n:n
        x = k*d;
        y = round(sqrt(R*R - x*x)) * sgn;
        sgn = -sgn;
        fprintf(1,'G0 X%d Y%d F6000\n',x+x0,y+y0);
        fprintf(1,'G1 X%d Y%d E %.3f F3000\n',x+x0,-y+y0,2*abs(y)*de);
    end
    de = de*1.5;
    fprintf(1,'G1 Z3 E-2\nG0 X%d Y%d F6000\nG1 Z.3 E2\n',x0,R+y0);
    for k=n:-1:-n
        y = k*d;
        x = round(sqrt(R*R - y*y)) * sgn;
        sgn = -sgn;
        fprintf(1,'G0 X%d Y%d F6000\n',x+x0,y+y0);
        fprintf(1,'G1 X%d Y%d E %.3f F3000\n',-x+x0,y+y0,2*abs(x)*de);
    end
end

