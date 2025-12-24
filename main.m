clear all;
clc;

Fs = 10000;
bpm = 70;

spm = bpm*4; %sixteenth notes per minute
spb = 60/spm; %seconds per beat(useful when sequencing);
samplesPerBeat = round(spb*Fs);
rest = zeros(samplesPerBeat,1)';

%defining 4th octave note values (our root notes we will use)
c4 = 262;
d4 = 294;
e4 = 330;
f4 = 349;
g4 = 392;
a4 = 440;
b4 = 494;

%creating kick drum
kickAttack = 0.001;
kickDecay = 0.2;
kickTone = c4/(2^3); % 2 octaves down from c4
lpfCutoff = 300;
snr = 28;
kd = kickDrum(kickAttack,kickDecay,kickTone,lpfCutoff,snr,Fs);

%creating hi hat
hatAttack = 0.001;
hatDecay = 0.08;
hhHpfCutoff = 1500;
hh = 0.4*hiHat(hatAttack,hatDecay,hhHpfCutoff,Fs)';

test = [1 2 3 5 476 72 62 2 61 12 6 26 6 56 1 1 2 34 1 1 1 1 1 2 2 4 41 ];
%Trying to sequence drums
kickRest = zeros(samplesPerBeat-length(kd),1)';
kickWithRest = [kd,kickRest];
kickBeat = [kickWithRest,rest,rest,rest,rest,rest,rest,rest];

hatRest = zeros(samplesPerBeat-length(hh),1)';
hatWithRest = [hh,hatRest];
hatBeat = [rest,rest,hatWithRest,hatWithRest,hatWithRest,rest,hatWithRest,hatWithRest];

drumBeat = kickBeat + hatBeat;
drumBeat = [drumBeat,drumBeat,drumBeat,drumBeat,drumBeat,drumBeat,drumBeat,drumBeat];

time = 4; %how many seconds to render

numSaws = 10; %number of saw waves
detune = 25; %max value that saw waves will be detuned by

%make a supersaw chord
ssc4 = SuperSaw(time,c4,numSaws,detune,Fs);
ssd4 = SuperSaw(time,d4,numSaws,detune,Fs);
sse4 = SuperSaw(time,34,numSaws,detune,Fs);
ssf4 = SuperSaw(time,f4,numSaws,detune,Fs);
ssg4 = SuperSaw(time,g4,numSaws,detune,Fs);
ssa4 = SuperSaw(time,a4,numSaws,detune,Fs);
ssb4 = SuperSaw(time,b4,numSaws,detune,Fs);


%octave down
ssd3 = SuperSaw(time,d4/2,numSaws,detune,Fs);
ssf3 = SuperSaw(time,f4/2,numSaws,detune,Fs);
ssa3 = SuperSaw(time,a4/2,numSaws,detune,Fs);
ssb3 = SuperSaw(time,b4/2,numSaws,detune,Fs);

%adding chords together
ssChord1 = ssd4 + ssf4 + ssa4;
ssChord2 = ssb3 + ssd4 + ssf4;
ssChord3 = ssd3 + ssf3 + ssa3;

%filtering and adding chord to supersaw
ssCutoff = 900;

ssAttack = 0.2;
ssDecay = 3.2;
ssSustain = 0;
ssSusLength = 0;
ssRelease = 0;
ssEnvelope = adsr(ssAttack,ssDecay,ssSustain,ssSusLength,ssRelease,Fs);
ssChord1 = ssChord1(1:length(ssEnvelope));
ssChord2 = ssChord2(1:length(ssEnvelope));
ssChord3 = ssChord3(1:length(ssEnvelope));

ssChord1 = ssChord1.*ssEnvelope;
ssChord2 = ssChord2.*ssEnvelope;
ssChord3 = ssChord3.*ssEnvelope;

ssChord1 = 0.2*lowpass(ssChord1,2*pi*ssCutoff/Fs);
ssChord2 = 0.2*lowpass(ssChord2,2*pi*ssCutoff/Fs);
ssChord3 = 0.2*lowpass(ssChord3,2*pi*ssCutoff/Fs);

samplesPer2Bars = samplesPerBeat*16;
ssRest = zeros(samplesPer2Bars-length(ssChord1),1)';
ssC1WithRest = [ssChord1,ssRest];
ssC2WithRest = [ssChord2,ssRest];
ssC3WithRest = [ssChord3,ssRest];
ssSequence = [ssC1WithRest,ssC2WithRest,ssC2WithRest,ssC3WithRest];

beatWithChord = ssSequence + drumBeat;

sound(beatWithChord,Fs)
% audiowrite('kickDrum.wav',kd,Fs)
% audiowrite('highhat.wav',hh,Fs)
audiowrite('beatWithChord.wav',beatWithChord,Fs)

%% plotting

% Read the audio file
[y, fs] = audioread('beatWithChord.wav');
% Calculate the time vector
t = (0:length(y)-1) / fs;
% Plot the time domain graph
plot(t, y);
xlabel('Time (seconds)');
ylabel('Amplitude');
title('Time Domain Graph of Audio Signal');

%% Read the audio file
[y, fs] = audioread('beatWithChord.wav');
% Calculate the length of the audio signal
n = length(y);
% Perform the FFT
Y = fft(y);
% Calculate the frequency axis
f = (0:n-1) * (fs / n);
% Take only the positive half of the spectrum
f = f(1:floor(n/2));
Y = Y(1:floor(n/2));
% Plot the frequency domain graph
plot(f, abs(Y));
% FOR LOG SCALE, REPLACE ABOVE LINE WITH semilogx(f, abs(Y));
xlabel('Frequency (Hz)');
ylabel('Magnitude');
title('Frequency Domain Graph of Audio Signal');


%% Read the audio file
[y, fs] = audioread('beatWithChord.wav');
% Define spectrogram parameters
windowSize = 512; % Window size for STFT
overlap = round(windowSize/2); % Overlap between consecutive windows
nfft = 1024; % Number of FFT points
% Generate the spectrogram
[S, F, T] = spectrogram(y, hamming(windowSize), overlap, nfft, fs);
%% Plot the spectrogram
figure;
imagesc(T, F, 10*log10(abs(S))); % Convert to dB scale
axis xy;
xlabel('Time (s)');
ylabel('Frequency (Hz)');
title('Spectrogram of Audio Signal');