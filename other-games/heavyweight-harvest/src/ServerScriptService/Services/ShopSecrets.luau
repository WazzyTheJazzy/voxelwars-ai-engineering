--!strict
-- ShopSecrets: the restock salt and the Atlantic pity offset. Server only (ServerScriptService) and
-- never replicated: with them a client could compute every future window's stock. Read only by
-- ShopService.stockFor, which asserts both ranges at init.

return table.freeze({
	SALT = 830264917, -- an integer in 1..2^30
	PITY_OFFSET = 23, -- an integer in 0..Balance.Shop.PityPeriodWindows - 1
})
