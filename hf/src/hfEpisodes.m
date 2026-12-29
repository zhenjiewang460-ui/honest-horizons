function E = hfEpisodes(on,Ts,bridge,minLen)
%HFEPISODES  Join samples of a logical signal to episodes, rows [first last].
%   BRIDGE  pauses up to this length [s] do not end an episode. Without it, every zero
%           crossing of an oscillating jerk would cut the episode.
%   MINLEN  shorter episodes are dropped [s], measured after bridging.
on = on(:)>0; d = diff([false;on;false]); s = find(d==1); e = find(d==-1)-1; E = zeros(0,2);
for i = 1:numel(s)
    if ~isempty(E) && s(i)-E(end,2)-1<=round(bridge/Ts), E(end,2) = e(i); else, E(end+1,:) = [s(i) e(i)]; end %#ok<AGROW>
end
E = E(E(:,2)-E(:,1)+1>=round(minLen/Ts),:);
end
