function c = hhStyle()
%HHSTYLE  Colours and sizes shared by all figures.
hex = @(s) [hex2dec(s(1:2)) hex2dec(s(3:4)) hex2dec(s(5:6))]/255;
c.blue = hex('257de0'); c.orange = hex('f47230'); c.aqua = hex('00b894'); c.violet = hex('6a4ce2'); c.red = hex('ec4647');
c.ink = hex('191919'); c.ink2 = hex('666666'); c.gray = hex('9a9a9a'); c.grid = hex('e6e6e6'); c.blueL = hex('cfe2fa'); c.orangeL = hex('fcdccb');
c.fs = 11;
end
