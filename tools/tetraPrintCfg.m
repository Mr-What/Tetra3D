function tetraPrintCfg(cfg,fd=1)
    fprintf(fd,'position_endstops=[ %.4f , %.4f , %.4f ]\n',cfg.position_endstops);
    fprintf(fd,'delta_radius:    %.4f\n',cfg.delta_radius);
    fprintf(fd,'tower_angles:    %.4f , %.4f\n',cfg.tower_angles);
    fprintf(fd,'arm_lengths:     %.4f , %.4f , %.4f\n',cfg.arm_lengths);
    fprintf(fd,'tilt_radial:     %.4f , %.4f , %.4f\n',cfg.tilt_radial);
    fprintf(fd,'tilt_tangential: %.4f , %.4f , %.4f\n',cfg.tilt_tangential);
end
