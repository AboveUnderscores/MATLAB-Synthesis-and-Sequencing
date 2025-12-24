function hat = hiHat(hatAttack,hatDecay,hpfCutoff,Fs)

%generating hat envelope
hatEnvelope = adsr(hatAttack,hatDecay,0,0,0,Fs);

%synthesizing hat sound
totalhatTime = hatAttack + hatDecay;

hatSamples = (0:1/Fs:totalhatTime);
hatSamples = hatSamples(1:length(hatSamples)-1);
hat = rand(length(hatSamples));
hat = highpass(hat,2*pi*hpfCutoff/Fs);

hat = hat.*hatEnvelope;

hat = hat/max(hat); %normalizing
end