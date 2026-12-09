function tetraEnvelope2obj(env,aa,za,fNam)
    gx = env;
    gy = env;
    gz = env;
    ca= cosd(aa(:));
    sa=sind(aa(:));
    nz=length(za);
    for k=1:nz
        gx(:,k) = ca .* env(:,k);
        gy(:,k) = sa .* env(:,k);
        gz(:,k) = za(k);
    end
    hold off;plot3(gx,gy,gz,'.');axis equal;grid on
    grid2obj (fNam, gx, gy, gz, "caps", true);
end
