#pragma once

class CPythonBattlePass : public CSingleton<CPythonBattlePass>
{
public:
	CPythonBattlePass();
	virtual ~CPythonBattlePass();

	bool	Initialize(const char* path);
	void	Destroy();

	const TBattlePassParser* GetBattlePassMap(uint32_t vnum);

	void UpdateBattlePass(const TPlayerBattlePass& info);
	void ClearPlayerBattlePass() { playerBattlePass.clear(); }

	void SetPoints(int32_t points) { this->points = points; }
	void SetPremium(bool isPremium) { this->isPremium = isPremium; }

	const auto& GetPlayerBattlePass() const { return playerBattlePass; }
	const auto& GetBattlePassSettings() const { return battlePassSettings; }
	
	std::tuple<int32_t, bool> GetPointsAndPremium() const { return std::make_tuple(points, isPremium); }

private:
	std::map<uint16_t, TBattlePassParser> missionMap;
	TBattlePassSettings battlePassSettings = {};

	std::vector<TPlayerBattlePass> playerBattlePass = {};

	int32_t points = 0;
	bool isPremium = false;

};


