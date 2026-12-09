% derive some useful coordinate parameters for Tetrahedron 3D printer
% kinematic model from input parameters
%
% Tower A is in the -x,-y quadrant (front left)
% Tower B is in the  x,-y quadrant (front right)
% Tower C is on the  x=0  axis     (rear)
%
% For interface (.cfg), we define :
%          delta_radius  (mm)
%          tower_angles (usually [210,330])
%          arm_lengths
%          tilt_radial      (towards origin)
%          tilt_tangential  (towards left as tower facing origin)
%          position_endstops (distance from z=0 plane to location of arm axis at endstop)
%          rotation_distance (how many mm movement/rotation)
%
% for kinematics (.kin), we convert these to:
%    base[3,3] -- base locations, Z's should be 0
%    dir[3,3]  -- tower travel direction, [0,0,1] for perfect linear delta.
%    arm_lengths[3]    -- length of arm from carriage to effector, same as interface
%    towerRadial[3,3]       -- basis vector pointing from tower towards center
%    towerTangential[3,3]   -- basis vector pointing from tower sideways
%
% Since there are fewer parameters, we optimize on the "human" parameters,
% but compute forward and reverse kinematics with the kinematic params.
%
% pre 260314, we were working with less parameters, but I fear that
% they would be hard to optimize due to high correlations.
% There are 2 more parameters here, but they are more "orthogonal".
% Earlier work also was based around using M codes to set parameters,
% but for klipper, I think parameters will be in printer.cfg, so I use
% longer variable names, similar to thise for linear_delta,
% for definition in a [printer] section
%
function tp=tetraGetParams(p0)
    if isfield(p0,"delta_radius")  % each tower, at base
        tp.cfg = tetraExtractCfgParams(p0);
        tp.kin = tetraKineticParams(p0);
    elseif isfield(p0,"printer")  % this must be from loadKlipperCfg.m
        tp = tetraGetParams(cfg2tetraDef(p0));
    elseif isfield(p0,'cfg')
        tp.cfg = tetraExtractCfgParams(p0.cfg);  % remove any diagnostics or data
        tp.kin = tetraKineticParams(tp.cfg);
    else
        tp.kin = p0;
        tp.cfg = tetraDefinitionParams(p0);
    end

    if norm(tp.cfg.position_endstops) > 3000
        disp(tp.cfg.position_endstops);
        disp('Very high endstops.  Is this OK?');
        keyboard
    end
end
                             
function kp = tetraKineticParams(p)
    kp.base = [ [-1,-1,0] ; [1,-1,0]; [0,0,1] ];
    kp.dir = [[0,0,1];[0,0,1];[0,0,1]];
    kp.arm = p.arm_lengths;
    kp.endstop = p.position_endstops;
    kp.mmPerRot = p.rotation_distances;
    dang = [p.tower_angles, 90];  % C defined at 90
    r = p.delta_radius;
    for n=1:3
        a = dang(n);
        q = r * [cosd(a), sind(a), 0];
        kp.base(n,:) = q;
        z = p.tilt_radial(n);
        t = p.tilt_tangential(n);
        %hat = [cosd(t) * sind(z), sind(t) * sind(z), cos(z)]
        %norm(hat)
        rHat = -q / norm(q);
        tHat = [-rHat(2), rHat(1), 0];
        sz = sind(z);
        st = sind(t);
        zh = sqrt(1 - sz*sz - st*st);
        kp.dir(n,:) = sind(z) * rHat + sind(t) * tHat + [0,0,zh];
    end
    % get full basis set for "tower coordinates".
    % Cache these for use in region of support (envelope) checks
    [tt,tr] = tetraTowerCoords(kp.dir);
    kp.towerRadial = tr;
    kp.towerTangential = tt;
end

        
function p = tetraDefinitionParams(k)
    p.arm_lengths = k.arm;
    p.delta_radius = 150;
    p.tower_angles = [210,330];
    p.tilt_radial = [0,0,0];
    p.tilt_tangential = [0,0,0];
    p.position_endstops = k.endstop;
    p.rotation_distances = [1,1,1] * 40;
    kp.base = [ [-1,-1,0] ; [1,-1,0]; [0,0,1] ];
    kp.dir = [[0,0,1],[0,0,1],[0,0,1]];

    p.delta_radius = k.base(3,2);
    for n=1:3
        q = k.base(n,:);
        r = norm(q);
        if n < 3
            p.tower_angles(n) = atan2d(q(2), q(1));
        end
        rHat = -q / norm(q);
        tHat =  [-q(2), q(1), 0];
        d = k.dir(n,:);
        p.tilt_radial(n) = atan2d(dot(rHat,d), d(3) );
        p.tilt_tangential(n) = atan2d(dot(tHat,d), d(3));
    end
end

% extract tetra parameter set from loadKlipperCfg.m printer.cfg file
function p = cfg2tetraDef(cfg)
    p = cfg.printer;
    s = [ cfg.stepper_a.position_endstop,
          cfg.stepper_b.position_endstop,
          cfg.stepper_c.position_endstop];
    r = [ cfg.stepper_a.rotation_distance,
          cfg.stepper_b.rotation_distance,
          cfg.stepper_c.rotation_distance];
    p.position_endstops = s(:)';
    p.rotation_distances = r(:)';
end

% Tower coords  X - tower up direction (k.dir)
%               Y - cross(Z,x) = tangential direction
%               Z - radial direction
function [tangential, radial] = tetraTowerCoords(dir)
    radial=zeros(3);
    tangential=zeros(3);
    for k=1:3
        up = dir(k,:);
        xy = up(1:2);
        xyn = norm(xy);
        xy = xy / xyn;
        dz = up(3);
        rHat = [xy * dz, -xyn];
        radial(k,:) = rHat;
        tHat = cross(rHat,up);
        tangential(k,:) = tHat;

        % check, should be all zeros
        err = [norm(up)-1,norm(tHat)-1,norm(rHat)-1;...
               dot(up,tHat),dot(up,rHat),dot(rHat,tHat)];
        if sum(abs(err(:))) > 1e-8
            dbstack
            fprintf(2,'Orthonormal check failed, tower %d\n',k)'
            keyboard
        end
    end
end
