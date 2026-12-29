function G = hf2Growth(x)
%HF2GROWTH  How calm builds up. X = time since the last jolt / T10. 0 at 0, 0.95 at 1.
%   AI candidate for the author's answers Q1 to Q3: longer is stronger, fast at first, then level.
G = 1-20.^(-x);
end
