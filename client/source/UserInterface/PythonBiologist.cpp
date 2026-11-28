#include "StdAfx.h"

#ifdef ENABLE_BIOLOGIST_RENEWAL_SYSTEM
#include "PythonBiologist.h"
CPythonBiologist::CPythonBiologist()
{
	Clear();
	bIsWindow = false;
}

CPythonBiologist::~CPythonBiologist()
{
	Clear();
	bIsWindow = false;
}

void CPythonBiologist::Clear()
{
	ZeroMemory(&m_vBiologistElements, sizeof(m_vBiologistElements));
	ZeroMemory(&m_vBiologistRewardPoints, sizeof(m_vBiologistRewardPoints));
	ZeroMemory(&m_vBiologistTimes, sizeof(m_vBiologistTimes));
}

void CPythonBiologist::SetElements(char* szTitle, DWORD dwLevelLimit, DWORD dwItemReq, DWORD dwItemReqCount, DWORD dwItemIncreaseRate, DWORD dwItemForgetTime)
{
	TPacketBiologistElements biologistElements;
	strcpy(biologistElements.szTitle, szTitle);
	biologistElements.dwLevelLimit = dwLevelLimit;
	biologistElements.dwItemReq = dwItemReq;
	biologistElements.dwItemReqCount = dwItemReqCount;
	biologistElements.dwItemIncreaseRate = dwItemIncreaseRate;
	biologistElements.dwItemForgetTime = dwItemForgetTime;
	m_vBiologistElements = biologistElements;
}
void CPythonBiologist::GetElements(char*& szTitle, DWORD& dwLevelLimit, DWORD& dwItemReq, DWORD& dwItemReqCount, DWORD& dwItemIncreaseRate, DWORD& dwItemForgetTime)
{
	szTitle = m_vBiologistElements.szTitle;
	dwLevelLimit = m_vBiologistElements.dwLevelLimit;
	dwItemReq = m_vBiologistElements.dwItemReq;
	dwItemReqCount = m_vBiologistElements.dwItemReqCount;
	dwItemIncreaseRate = m_vBiologistElements.dwItemIncreaseRate;
	dwItemForgetTime = m_vBiologistElements.dwItemForgetTime;
}

void CPythonBiologist::SetRewardPoints(DWORD dwRewardBonusVnum0, DWORD dwRewardBonusVnum1, DWORD dwRewardBonusVnum2, DWORD dwRewardBonusValue0, DWORD dwRewardBonusValue1, DWORD dwRewardBonusValue2)
{
	TPacketBiologistRewardPoints biologistRewardPoints;
	biologistRewardPoints.dwRewardBonusVnum[0] = dwRewardBonusVnum0;
	biologistRewardPoints.dwRewardBonusVnum[1] = dwRewardBonusVnum1;
	biologistRewardPoints.dwRewardBonusVnum[2] = dwRewardBonusVnum2;
	biologistRewardPoints.dwRewardBonusValue[0] = dwRewardBonusValue0;
	biologistRewardPoints.dwRewardBonusValue[1] = dwRewardBonusValue1;
	biologistRewardPoints.dwRewardBonusValue[2] = dwRewardBonusValue2;
	m_vBiologistRewardPoints = biologistRewardPoints;
}
void CPythonBiologist::GetRewardPoints(DWORD& dwRewardBonusVnum0, DWORD& dwRewardBonusVnum1, DWORD& dwRewardBonusVnum2, DWORD& dwRewardBonusValue0, DWORD& dwRewardBonusValue1, DWORD& dwRewardBonusValue2)
{
	dwRewardBonusVnum0 = m_vBiologistRewardPoints.dwRewardBonusVnum[0];
	dwRewardBonusVnum1 = m_vBiologistRewardPoints.dwRewardBonusVnum[1];
	dwRewardBonusVnum2 = m_vBiologistRewardPoints.dwRewardBonusVnum[2];
	dwRewardBonusValue0 = m_vBiologistRewardPoints.dwRewardBonusValue[0];
	dwRewardBonusValue1 = m_vBiologistRewardPoints.dwRewardBonusValue[1];
	dwRewardBonusValue2 = m_vBiologistRewardPoints.dwRewardBonusValue[2];
}

void CPythonBiologist::SetTime(int iTime)
{
	TPacketBiologistTime biologistTime;
	biologistTime.iTime = iTime;
	m_vBiologistTimes = biologistTime;
}
void CPythonBiologist::GetTime(int& iTime)
{
	iTime = m_vBiologistTimes.iTime;
}
#endif
