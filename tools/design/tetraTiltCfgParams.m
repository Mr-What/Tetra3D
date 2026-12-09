% twrLen -- length of tower extrusions
% baseRailZ -- carriage center pathtowers go this length height above table to z==0
% rApex  -- at apex bracket, carriage motion axis radius
% Arm length chosen for max envelope radius at z==0
%
% baseRailZ  -- from table to top of base rail
% rApex      -- delta radius at apex bracket, ~r(to tower face) - (a bit less than 15 ~= carriage offset) - effector_offset (30) :  rApex ~= 55- 
function [cfg,rEnv] = tetraTiltCfgParams(tilt_radial, twrLen=1500, baseRailZ=80, rApex=20)
    theta = 90 - tilt_radial;
    ct = cosd(theta);
    st = sind(theta);
    % twrLen = baseRailZ/sind(theta) + railLen + rApex/cos(tilt_radial)
    dTop = rApex / cosd(tilt_radial);  % distance along tower direction from top of tower to tetrahedral apex
    dBot = baseRailZ / st; % distance in tower direction from z==0 to bottom of physical tower

    dApex = twrLen - dBot - dTop;  % carriage position at apex
    cfg.delta_radius = ct * dApex;
    cfg.tower_angles=[210,330];
    cfg.tilt_radial = [0,0,0] + tilt_radial;
    cfg.tilt_tangential = [0,0,0];
    cfg.position_endstops = [0,0,0]+dApex-100;  % leave room for idler, endstop...
    cfg.rotation_distances = [0,0,0] + 40;         % defined, but not used

    %initialGuess = 1.66 * cfg.delta_radius;  % rough guess for a possible arm length
    initialGuess = twrLen/3;  % rough guess for a possible arm length
    initialStep = 5;
    smallBox=.1;
    maxIterations=200;

    global tetra
    tetra.callCount = 0;
    
    [fit,nEval,status,err] = SimplexMinimize(...
        @(p) armLengthMetric(p,cfg),...
        initialGuess, initialStep, smallBox, maxIterations);

    cfg.arm_lengths = [0,0,0] + fit;
    rEnv = 1000 - err;
    lbl=sprintf('tilt=%d : bed envelope %d ; arms %d\n',...
                tilt_radial,round(rEnv),round(fit))

    cfg.arm_lengths=[0,0,0]+fit;
    zLevels = [0,100,200,400];
    ang=[0:5:359];
    [practical, physical, code, kin] = tetraEnvelope(cfg,ang,zLevels);
    code=code'; % make row vector to make less lines in .mat file
    save('-text',sprintf('env%02d.mat',tilt_radial),...
         'cfg','ang','zLevels','practical','code');
    hold off;
    tetraPlotEnvelope(practical,ang,zLevels);
    title(lbl);
    view(0,90);
    pause(1);
    print('-dpng',sprintf('env%02d.png',tilt_radial));
    hold off
end

function metric = armLengthMetric(a,cfg)
    cfg.arm_lengths = [0,0,0] + a;
    % find radius inside envelope at z==0
    ang = [0:10:359];
    zLevels = 0;%[0,100,200,400];
    [practical, physical, code, kin] = tetraEnvelope(cfg,ang,zLevels);
    rEnv = min(practical);
    metric = 1000 - rEnv(1); % we want maxima, not minima

    global tetra
    fprintf(1,'%4d %8.1f %5.1f\n',tetra.callCount,a,rEnv);
    tetra.callCount = tetra.callCount+1;
end
