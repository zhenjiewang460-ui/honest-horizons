function j = hf2AuthorSignal()
%HF2AUTHORSIGNAL  Exercise signal, 10 Hz, m/s^3. Simple numbers for a calculation by hand.
%   20 s of nothing, jolt 1, 5 s of slight shaking (+0.4, -0.4, ...), jolt 2, 10 s of nothing.
%   Jolt 1: 0.4 s of -4. Jolt 2: 0.9 s of -5.
j = [zeros(200,1);-4*ones(4,1);repmat([0.4;-0.4],25,1);-5*ones(9,1);zeros(100,1)];
end
