function[saw] = createSaw(frequency,t)
    saw = sawtooth(2*pi*frequency.*t + pi*rand());
end