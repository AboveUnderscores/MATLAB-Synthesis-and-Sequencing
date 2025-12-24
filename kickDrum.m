function kick = kickDrum(kickAttack,kickDecay,kickTone,lpfCutoff,snr,Fs)

%generating kick envelope
kickEnvelope = adsr(kickAttack,kickDecay,0,0,0,Fs);

%synthesizing kick sound
totalKickTime = kickAttack + kickDecay;

kickSamples = (0:1/Fs:totalKickTime);
kickSamples = kickSamples(1:length(kickSamples)-1);
kickBoom = sin(2*pi*kickTone*kickSamples);
kick = awgn(kickBoom,snr);
kick = lowpass(kick,2*pi*lpfCutoff/Fs);

kick = kick.*kickEnvelope;

kick = kick/max(kick); %normalizing
end