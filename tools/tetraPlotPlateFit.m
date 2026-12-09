%function q = tetraPlotPlateFit(meas,template [,w,mag,rem,reScale])
% pm  -- plate measurement, dimple vertex X,Y locations
% tp  -- designed template dimple vertex positions (N,2)
% w   -- weights (default even weighting)
% mag -- Magnify display of residual error by this much in plot (20)
% rem -- remark for title of plot
% reScale -- re-scale for best fit (false)
function q = tetraPlotPlateFit(pm,tp,w=ones(rows(tp),1)/rows(tp),...
                               mag=20,rem='',guessScale=false)
    sclFit = tetraGuessPlateScale(pm,tp,w);
    fprintf(1,'Estimated template scale : %.6f\n',sclFit);
    if guessScale
        scl = sclFit;
    else
        scl = 1;
    end
    
    [theta,x0,y0,q] = rigidTransform2D(pm(:,1:2),tp*scl,w);
    q.rot = theta;    % pass back xform paramaters in result struct
    q.shift = [x0,y0];
    q.templateScale = scl;
    
    hold off
    plot(pm(:,1),pm(:,2),'bo');
    grid on
    hold on
    xlabel X
    ylabel Y
    plot(q.fit(:,1),q.fit(:,2),'rd');

    plot([tp(:,1),q.fit(:,1)]',[tp(:,2),q.fit(:,2)]','m');

    dataMax = max(abs([pm(:);tp(:);q.fit(:)]));
    d = 5*(ceil(dataMax/5));
    axis([-d,d,-d,d]);

    q.err = pm(:,1:2) - q.fit;
    rms = sqrt(mean(sum(q.err .* q.err,2)));
    meanErr=mean(q.err);
    sdErr = std(norm(q.err,2,'rows'));
    fprintf('Mean err=[%.4f, %.4f]   std(norm)=%.4f\n',meanErr,sdErr);
    label=sprintf('%s Plate fit RMSE=%.3f\nrot=%.3fdeg  shift=[%.3f,%.3f]  mag %d',...
                  rem, rms, theta, x0, y0, round(mag))
    title(label);

    % magnify error for plot
    x = [q.fit(:,1), q.fit(:,1) + mag*q.err(:,1)];
    y = [q.fit(:,2), q.fit(:,2) + mag*q.err(:,2)];
    plot(x',y','r');
    hold off
end

% guess template scale, usually shrinkage in 3D print
function scl = tetraGuessPlateScale(pm,tp,w)
    initialGuess = 1;
    initialStep = 0.05;
    smallBox = 0.000001;
    maxIterations = 99;
    [scl,nEval,status,err] = SimplexMinimize(...
        @(p) tetraPlateFitRMS(p, pm, tp, w),...
   	initialGuess, initialStep, smallBox, maxIterations);
end

function rms = tetraPlateFitRMS(scl,meas,template,w)
    [theta,x0,y0,q] = rigidTransform2D(meas(:,1:2), template*scl, w);
    rms = q.rms;
end
