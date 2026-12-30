-- Мостик между серверными скриптами: гонка просит выдать монеты, выдаёт их только Pets.server.luau.
local Rewards = {
	race = nil :: ((player: Player, coins: number, place: number) -> ())?,
}

return Rewards
