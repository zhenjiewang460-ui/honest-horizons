function T = hf2Pairs()
%HF2PAIRS  Invented jerk signals of 120 s (10 Hz). Partners have the same samples in another order.
%   P1  same jolts at the same times, slight shaking before them or after them     -> only A
%   P2  same pauses, the long one first or last                                    -> only B
%   P3  four jolts in a burst, or 12 s apart                                       -> A and B, not separable
%   P4  same times, all jolts in one direction, or every second one mirrored       -> only B
%   X   2 x 2: the ride before the target jolt (calm, shaking) and earlier jolts (none, two)
%   Speed and acceleration return to zero in every block. Synthetic, written with AI (Claude).
J = 3*hf2Wave(2); W = repmat(hf2Wave(3),6,1); W2 = [W;W]; z = @(s) zeros(round(10*s),1); T = struct('name',{},'j',{},'target',{});
add('P1a shaking before the jolts',[z(20);J;z(2);W;J;z(2);W;J;z(54)]);
add('P1b shaking after the jolts',[z(20);J;z(20);J;z(20);J;z(9);W2;z(9)]);
t = (numel(J)-find(abs(J)>=1.5,1,'last'))/10;                                 % quiet tail of a jolt, part of every later pause
add('P2a long pause first',[z(60+t);J;z(12);J;z(12);J;z(12);J;z(16-t)]);
add('P2b long pause last',[z(12+t);J;z(12);J;z(12);J;z(60);J;z(16-t)]);
add('P3a burst',[z(20);J;z(1);J;z(1);J;z(1);J;z(89)]);
add('P3b 12 s apart',[z(20);J;z(12);J;z(12);J;z(12);J;z(56)]);
add('P4a one direction',[z(20);J;z(12);J;z(12);J;z(12);J;z(56)]);
add('P4b alternating',[z(20);J;z(12);-J;z(12);J;z(12);-J;z(56)]);
H = [J;z(10);J;z(10)]; F = [z(10);J;z(10);J]; r = [z(2);W];
add('X1 calm, no earlier jolt',[z(5);z(24);z(20);J;F;r;z(25)],49);
add('X2 shaking, no earlier jolt',[z(5);z(24);r;J;F;z(20);z(25)],49);
add('X3 calm, two earlier jolts',[z(5);H;z(20);J;z(24);r;z(25)],49);
add('X4 shaking, two earlier jolts',[z(5);H;r;J;z(24);z(20);z(25)],49);
    function add(n,j,t), if nargin<3, t = NaN; end, T(end+1) = struct('name',n,'j',j,'target',t); end
end
