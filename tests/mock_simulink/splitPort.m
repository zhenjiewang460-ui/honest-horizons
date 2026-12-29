function [b,n] = splitPort(sys,s)
i = find(s=='/',1,'last'); b = [sys '/' s(1:i-1)]; n = str2double(s(i+1:end));
end
