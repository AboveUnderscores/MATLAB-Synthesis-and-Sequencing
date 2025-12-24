function superSaw = SuperSaw(time,freq,numSaws,detune,Fs)

    t = 0:1/(Fs-1):time;

    superSaw = createSaw(freq,t);
    for c = 1:numSaws-1
       dt = (detune/2)-detune*rand(); %detunes waves by a random Hz value determined by detune
       superSaw = superSaw + createSaw(freq+dt,t);
    end
    superSaw = 0.1*superSaw; %making it so your eardrums dont blow out

end