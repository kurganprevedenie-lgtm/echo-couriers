-- Меняет надпись, только если она правда другая. Нужно там, где текст ставят каждый кадр:
-- иначе телефон заново рисует буквы, а перевод на английский каждый раз переписывает их ещё раз.
local last: { [Instance]: string } = setmetatable({}, { __mode = "k" }) :: any

return function(label: TextLabel | TextButton, text: string)
	if last[label] ~= text then
		last[label] = text
		local target = label :: any
		target.Text = text
	end
end
