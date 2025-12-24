function[out] = adsr(attack, decay, sustain, suslength, release, Fs)
    t_attack = linspace(0, 1, Fs*attack);
    t_decay = linspace(1, sustain, decay*Fs);
    t_sustain = (ones(suslength*Fs, 1) * sustain)';
    t_release = linspace(sustain, 0, release*Fs);
    
    out = [t_attack, t_decay, t_sustain, t_release];
end
