#pragma once

#ifdef ENABLE_BIOLOGIST_RENEWAL_SYSTEM
#include "Packet.h"

class CPythonBiologist : public CSingleton<CPythonBiologist>
{
public:
	CPythonBiologist();
	virtual ~CPythonBiologist();

	void Clear();
	void SetWindowState(bool bState) { bIsWindow = bState; }
	bool IsWindowShow() { return bIsWindow; }

	void SetElements(char* szTitle, DWORD dwLevelLimit, DWORD dwItemReq, DWORD dwItemReqCount, DWORD dwItemIncreaseRate, DWORD dwItemForgetTime);
	void GetElements(char*& szTitle, DWORD& dwLevelLimit, DWORD& dwItemReq, DWORD& dwItemReqCount, DWORD& dwItemIncreaseRate, DWORD& dwItemForgetTime);

	void SetRewardPoints(DWORD dwRewardBonusVnum0, DWORD dwRewardBonusVnum1, DWORD dwRewardBonusVnum2, DWORD dwRewardBonusValue0, DWORD dwRewardBonusValue1, DWORD dwRewardBonusValue2);
	void GetRewardPoints(DWORD& dwRewardBonusVnum0, DWORD& dwRewardBonusVnum1, DWORD& dwRewardBonusVnum2, DWORD& dwRewardBonusValue0, DWORD& dwRewardBonusValue1, DWORD& dwRewardBonusValue2);

	void SetTime(int iTime);
	void GetTime(int& iTime);

private:
	bool bIsWindow;

protected:
	TPacketBiologistElements m_vBiologistElements;
	TPacketBiologistRewardPoints m_vBiologistRewardPoints;
	TPacketBiologistTime m_vBiologistTimes;
};
#endif
