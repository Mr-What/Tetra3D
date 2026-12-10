% compute envelope radius at bed for a span of arm lengths
function rEnv = tetraBedRadius(p,armLen=[180:10:350])
    a = [0:5:359];
    z=[0,10,100];
    rEnv=armLen;
    for k = 1:length(armLen)
        p.arm_lengths = armLen(k) + [0,0,0];
        [practical, physical, envCode, pk] = tetraEnvelope(p,a,z);
        rEnv(k) = min(practical(:,1));
        disp([armLen(k),rEnv(k)]);
    end
end


