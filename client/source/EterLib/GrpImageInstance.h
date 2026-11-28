#pragma once

#include "GrpImage.h"
#include "GrpIndexBuffer.h"
#include "GrpVertexBufferDynamic.h"
#include "Pool.h"
#include "../UserInterface/Locale_inc.h"

class CGraphicImageInstance
{
	public:
		static DWORD Type();
		BOOL IsType(DWORD dwType);

	public:
		CGraphicImageInstance();
		virtual ~CGraphicImageInstance();

		void Destroy();

#ifdef ENABLE_WINDOW_SLIDE_EFFECT
		void Render(const double scaling = 1.0);
#else
#if defined(__BL_CLIP_MASK__)
		void Render(RECT* rMask = nullptr);
#else
		void Render();
#endif
#endif


		void SetDiffuseColor(float fr, float fg, float fb, float fa);
		void SetPosition(float fx, float fy);
		void SetScale(float fx, float fy);

		void SetImagePointer(CGraphicImage* pImage);
		void ReloadImagePointer(CGraphicImage* pImage);
		bool IsEmpty() const;

		int GetWidth();
		int GetHeight();

		CGraphicTexture * GetTexturePointer();
		const CGraphicTexture &	GetTextureReference() const;
		CGraphicImage * GetGraphicImagePointer();

		bool operator == (const CGraphicImageInstance & rhs) const;

#if defined(__BL_ENABLE_PICKUP_ITEM_EFFECT__)
		D3DXCOLOR& GetDiffuseColor() { return m_DiffuseColor; };
#endif

	protected:
		void Initialize();

#ifdef ENABLE_WINDOW_SLIDE_EFFECT
		virtual void OnRender(const double scaling = 1.0);
#else
#if defined(__BL_CLIP_MASK__)
		virtual void OnRender(RECT* rMask);
#else
		virtual void OnRender();
#endif
#endif
		virtual void OnSetImagePointer();

		virtual BOOL OnIsType(DWORD dwType);

	protected:
		D3DXCOLOR m_DiffuseColor;
		D3DXVECTOR2 m_v2Position;
		D3DXVECTOR2 m_v2Scale;

		CGraphicImage::TRef m_roImage;

	public:
		static void CreateSystem(UINT uCapacity);
		static void DestroySystem();

		static CGraphicImageInstance* New();
		static void Delete(CGraphicImageInstance* pkImgInst);

		static CDynamicPool<CGraphicImageInstance>		ms_kPool;
};
