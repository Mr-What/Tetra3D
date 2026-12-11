% do a parameter sweep of radial tilt on typical frame
% vs.  envelope at bed and arm length

tilt = [8:18];
n = length(tilt);

% generate data
for t=tilt
    if exist(sprintf('env%02d.mat',t),'file') != 2
        tetraTiltCfgParams(t); % this takes a while
    end
end

% analyse data
rEnv=zeros(n,4);
hold off
for k=1:n
    load(sprintf('env%02d.mat',tilt(k)));
    rEnv(k,:) = min(practical);
    cfgV(k)=cfg;
    arm(k) = cfg.arm_lengths(1);
    rd(k) = cfg.delta_radius;
    hold off
    tetraPlotPose(cfg);
    fprintf(1,'%d base ext length estimate : %d\n',tilt(k),...
            round((cfg.delta_radius+44) * 1.57));
end

hold off
plot(tilt,rEnv(:,1),'o-');
grid on; hold on
xlabel('tilt(deg)');
ylabel mm
plot(tilt,arm,'s-');
plot(tilt,rd,'^-');
legend('envelope radius','arm length','delta radius');

% print a table with some useful stats
disp('tilt|arm|envelope|base|notes');
for k=1:n
    c=cfgV(k);
    fprintf(1,'%d | %d | %d | %d |\n',round([c.tilt_radial(1),...
            c.arm_lengths(1), rEnv(k,1)*2, (c.delta_radius+44)*1.57]));
end
                                            
%for k=1:n, hold off; tetraPlotPose(cfgV(k)); end

% don't need this.  convert -reverse or -duplicate 1,-2-1 will do this.
%for k=1:length(tilt)
%    cmd=sprintf('ln -s pose%02d.png frm%02d.png',tilt(k),k);
%    disp(cmd);
%end
%for m=length(tilt)-1:-1:2
%    k=k+1;
%    cmd=sprintf('ln -s pose%02d.png frm%02d.png',tilt(m),k);
%    disp(cmd);
%end
% 1. Build a shared palette: tile all frames side by side, quantize to 8 colors, keep one pixel per color
%convert frm??.png +append -colors 64 -unique-colors palette.png
%
% 2. Assemble the GIF using that palette for every frame (no dithering)
%convert -delay 200 -loop 0 frm??.png -dither None -remap palette.png -layers optimize pose.gif

%convert -delay 120 -loop 0 pose??.png -coalesce -layers optimize -dither None -remap palette.png poseC.gif
%convert -delay 120 -loop 0 pose??.png -coalesce -layers optimize -dither None +remap poseC.gif
%convert -delay 120 -loop 0 pose??.png -layers optimize +remap poseD.gif
% C and D seem same but no 'sentry' order, and half size of A
%convert -delay 120 -loop 0 pose??.png -duplicate 1,-2-1 -layers optimize -dither None +remap poseA.gif
%convert pose??.png -set delay 120 -reverse pose??.png -set delay 200 -loop 0 poseB.gif % no. this displays slow and is largest
