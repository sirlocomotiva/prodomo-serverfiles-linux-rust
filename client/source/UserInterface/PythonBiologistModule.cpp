#include "StdAfx.h"

#ifdef ENABLE_BIOLOGIST_RENEWAL_SYSTEM
#include "PythonNetworkStream.h"
#include "PythonBiologist.h"
#include "PythonPlayer.h"

PyObject* biologistSendOpenRequest(PyObject* poSelf, PyObject* poArgs)
{
	CPythonNetworkStream& rkNetStream = CPythonNetworkStream::Instance();
	rkNetStream.SendBiologistOpenPacket();
	return Py_BuildNone();
}

PyObject* biologistSendProvidesMaterialRequest(PyObject* poSelf, PyObject* poArgs)
{
	BYTE byIsElixirUse;
	if (!PyTuple_GetInteger(poArgs, 0, &byIsElixirUse))
		return Py_BuildException();

	BYTE byIsBookTimeUse;
	if (!PyTuple_GetInteger(poArgs, 1, &byIsBookTimeUse))
		return Py_BuildException();

	CPythonNetworkStream& rkNetStream = CPythonNetworkStream::Instance();
	rkNetStream.SendBiologistProvidesMaterialPacket(byIsElixirUse, byIsBookTimeUse);
	return Py_BuildNone();
}

PyObject* biologistSendChosenAffectPackett(PyObject* poSelf, PyObject* poArgs)
{
	BYTE byChosenAffect;
	if (!PyTuple_GetInteger(poArgs, 0, &byChosenAffect))
		return Py_BuildException();

	CPythonNetworkStream& rkNetStream = CPythonNetworkStream::Instance();
	rkNetStream.SendChosenAffectPacket(byChosenAffect);
	return Py_BuildNone();
}

PyObject* biologistSendDecreaseTimePacket(PyObject* poSelf, PyObject* poArgs)
{
	BYTE byDecreaseTimeIndex;
	if (!PyTuple_GetInteger(poArgs, 0, &byDecreaseTimeIndex))
		return Py_BuildException();

	CPythonNetworkStream& rkNetStream = CPythonNetworkStream::Instance();
	rkNetStream.SendDecreaseTimePacket(byDecreaseTimeIndex);
	return Py_BuildNone();
}

PyObject* biologistGetElements(PyObject* poSelf, PyObject* poArgs)
{
	char* szName;
	DWORD dwLevelLimit, dwItemReq, dwItemReqCount, dwItemIncreaseRate, dwItemForgetTime;

	CPythonBiologist::Instance().GetElements(szName, dwLevelLimit, dwItemReq, dwItemReqCount, dwItemIncreaseRate, dwItemForgetTime);
	return Py_BuildValue("siiiii", szName, dwLevelLimit, dwItemReq, dwItemReqCount, dwItemIncreaseRate, dwItemForgetTime);
}

PyObject* biologistGetTime(PyObject* poSelf, PyObject* poArgs)
{
	int iTime;
	CPythonBiologist::Instance().GetTime(iTime);
	return Py_BuildValue("i", iTime);
}

PyObject* biologistGetRewardPoints(PyObject* poSelf, PyObject* poArgs)
{
	DWORD dwRewardBonusVnum0, dwRewardBonusVnum1, dwRewardBonusVnum2, dwRewardBonusValue0, dwRewardBonusValue1, dwRewardBonusValue2;
	CPythonBiologist::Instance().GetRewardPoints(dwRewardBonusVnum0, dwRewardBonusVnum1, dwRewardBonusVnum2, dwRewardBonusValue0, dwRewardBonusValue1, dwRewardBonusValue2);
	return Py_BuildValue("iiiiii", dwRewardBonusVnum0, dwRewardBonusVnum1, dwRewardBonusVnum2, dwRewardBonusValue0, dwRewardBonusValue1, dwRewardBonusValue2);
}

PyObject* biologistGetItemsTaken(PyObject* poSelf, PyObject* poArgs)
{
	return Py_BuildValue("i", CPythonPlayer::Instance().GetStatus(POINT_BIOLOGIST_ITEMS_TAKEN));
}

PyObject* biologistIsWindowShow(PyObject* poSelf, PyObject* poArgs)
{
	return Py_BuildValue("b", CPythonBiologist::Instance().IsWindowShow());
}

void initBiologist()
{
	static PyMethodDef s_methods[] = {
		{ "SendOpenRequest",				biologistSendOpenRequest,				METH_VARARGS },
		{ "SendProvidesMaterialRequest",	biologistSendProvidesMaterialRequest,	METH_VARARGS },
		{ "SendChosenAffectPacket",			biologistSendChosenAffectPackett,		METH_VARARGS },
		{ "SendDecreaseTimePacket",			biologistSendDecreaseTimePacket,		METH_VARARGS },

		{ "GetElements",					biologistGetElements,					METH_VARARGS },
		{ "GetRewardPoints",				biologistGetRewardPoints,				METH_VARARGS },
		{ "GetTime",						biologistGetTime,						METH_VARARGS },
		{ "GetItemsTaken",					biologistGetItemsTaken,					METH_VARARGS },
		{ "IsWindowShow",					biologistIsWindowShow,					METH_VARARGS },
		{ NULL,								NULL,									NULL		 }
	};

	PyObject* pModule = Py_InitModule("biologist", s_methods);
}
#endif