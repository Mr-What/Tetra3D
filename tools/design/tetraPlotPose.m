function tetraPlotPose(cfg,z=[0,100,200,400],ang=[90,-90])

    % draw towers
    tp = tetraGetParams(cfg);
    env = tetraEnvelope(cfg,ang,z);
    kp=tp.kin;
    for k=1:3
        
        p0   = kp.base(k,:);
        vHat = kp.dir(k,:);
        pTop = p0 + kp.endstop(k)*vHat;
        plot3([p0(1),pTop(1)],[p0(2),pTop(2)],[p0(3),pTop(3)],...
              'k','linewidth',5);
        if k==1
            hold on
            grid on
            axis equal
            xlabel X
            ylabel Y
        end
    end
    plotPose(kp,[0,0,0],'c');
    env = tetraEnvelope(cfg,ang,z);
    clrs=['r','g','b','m'];
    tMax=0;
    zMax=0;
    for ka=1:length(ang)
        aa = ang(ka);
        ca = cosd(aa);
        sa = sind(aa);
        for kz=1:length(z)
            zz = z(kz);
            r = env(ka,kz);
            [z1,abc] = plotPose(kp,[r*ca,r*sa,zz],clrs(kz));
            tMax = max([tMax,abc]);
            zMax = max([zMax,z1]);
        end
    end
    view(-50,30);
    zMax
    t = cfg.tilt_radial(1);
    title(sprintf('tilt=%d  arms=%d  deltaRadius=%d  twrMax=%d',t,...
                  round(cfg.arm_lengths(1)),...
                  round(cfg.delta_radius),...
                  round(tMax)));
    pause(1);
    print('-dpng',sprintf('pose%02d.png',t));
end

function [zMax,abc] = plotPose(kp,p,clr='c')
    abc=cart2tetra(kp,p);
    zMax = 0;
    tMax=0;
    for k=1:3
        q = kp.base(k,:) + abc(k) * kp.dir(k,:);
        zMax = max([zMax,q]);
        plot3([p(1),q(1)],[p(2),q(2)],[p(3),q(3)],clr);
    end
end

