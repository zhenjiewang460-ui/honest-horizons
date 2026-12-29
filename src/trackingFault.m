function j = trackingFault(S)
%TRACKINGFAULT  Samples at which the recorded track is physically impossible.
%   Over 1 s the position differs by more than 2.5 m from the middle of its neighbours,
%   which needs more than 10 m/s^2. Position noise of 0.2 m gives about 2 m/s^2, a car on
%   dry asphalt reaches 8 to 9 m/s^2. Such a step means that the video tracking lost the car.
n = numel(S.y); i = (6:n-5)'; i = i(S.seg(i-5)==S.seg(i+5)); j = false(n,1);
j(i) = abs(S.y(i+5)-2*S.y(i)+S.y(i-5))/0.25>10;
end
