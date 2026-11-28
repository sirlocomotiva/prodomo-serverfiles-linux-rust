# Client engine

The Reference client's engine below its Python modules: one row per system in a C++ library of
`client/source/`. A row is ported when a headless Godot test shows the Godot client's engine
doing what the cited files do (timings in the original's units, the same data files read the
same way). The Godot client keeps its engine in `godot_client/scripts/` and `godot_client/native/`
and audits it against these rows (ADR-0009, `docs/STATUS.md` G6).

Kept by hand, unlike the other tables in this folder. A row's `source` names the files the
system lives in; edit any column.

| id | source | what | status | scenario | note |
|---|---|---|---|---|---|
| `engine.base.files` | `source/EterBase/FileLoader.cpp`, `MappedFile.cpp`, `FileDir.cpp`, `TempFile.cpp` | Reading files and directories, mapped files | missing |  |  |
| `engine.base.crypto` | `source/EterBase/tea.cpp`, `cipher.cpp`, `CRC32.cpp` | TEA, the session cipher hooks, CRC32 | missing |  |  |
| `engine.base.compress` | `source/EterBase/lzo.cpp` | LZO and the compressed-block header | missing |  |  |
| `engine.base.random_timer` | `source/EterBase/Random.cpp`, `Timer.cpp` | Random numbers and the frame clock | missing |  |  |
| `engine.pack.read` | `source/EterPack/EterPack.cpp`, `EterPackManager.cpp`, `EterPackCursor.cpp` | Pack index and entry reading, the search order between packs and folders | missing |  |  |
| `engine.pack.hybrid_crypt` | `source/EterPack/EterPackPolicy_CSHybridCrypt.cpp` | The packs' hybrid encryption keys | missing |  |  |
| `engine.image.decode` | `source/EterImageLib/Image.cpp`, `DXTCImage.cpp`, `TGAImage.cpp`, `source/EterLib/JpegFile.cpp`, `TargaResource.cpp` | DDS, TGA and JPEG decoding | missing |  |  |
| `engine.locale.codec` | `source/EterLocale/StringCodec.cpp`, `Arabic.cpp`, `Japanese.cpp`, `StringCodec_Vietnamese.cpp` | Code pages and the right-to-left and double-byte text rules | missing |  |  |
| `engine.lib.resources` | `source/EterLib/Resource.cpp`, `ResourceManager.cpp`, `FileLoaderThread.cpp`, `ReferenceObject.cpp` | Resource cache, reference counting, background loading | missing |  |  |
| `engine.lib.text_files` | `source/EterLib/TextFileLoader.cpp`, `parser.cpp`, `Util.cpp` | The group text file format (`.msm`, `.msa`, `.mse`, `.mss`, `.txt` groups) | missing |  |  |
| `engine.lib.device` | `source/EterLib/GrpDevice.cpp`, `GrpDetector.cpp`, `StateManager.cpp`, `GrpScreen.cpp`, `GrpBase.cpp` | The render device, render states, screen transforms | missing |  |  |
| `engine.lib.buffers_shaders` | `source/EterLib/GrpVertexBuffer*.cpp`, `GrpIndexBuffer.cpp`, `GrpPixelShader.cpp`, `GrpVertexShader.cpp`, `GrpD3DXBuffer.cpp` | Vertex and index buffers, shaders | missing |  |  |
| `engine.lib.textures` | `source/EterLib/GrpTexture.cpp`, `GrpImageTexture.cpp`, `GrpImage.cpp`, `GrpSubImage.cpp`, `GrpShadowTexture.cpp`, `BlockTexture.cpp`, `GrpDIB.cpp`, `DibBar.cpp` | Textures, `.sub` sub-images, shadow textures, DIB bars | missing |  |  |
| `engine.lib.image_instances` | `source/EterLib/GrpImageInstance.cpp`, `GrpExpandedImageInstance.cpp`, `GrpMarkInstance.cpp`, `GrpRatioInstance.cpp` | 2D image drawing: plain, expanded (scale, rotation, rendering mode), marks, ratio | missing |  |  |
| `engine.lib.text` | `source/EterLib/GrpText.cpp`, `GrpTextInstance.cpp`, `GrpFontTexture.cpp`, `TextTag.cpp`, `TextBar.cpp` | Fonts, glyph textures, text layout, colour and hyperlink tags | missing |  |  |
| `engine.lib.colors` | `source/EterLib/GrpColor.cpp`, `GrpColorInstance.cpp`, `ColorTransitionHelper.cpp` | Colours and colour transitions | missing |  |  |
| `engine.lib.camera` | `source/EterLib/Camera.cpp`, `source/UserInterface/CameraProcedure.cpp` | The camera: distance, pitch, rotation, collision, the mouse and key bindings that move it | missing |  |  |
| `engine.lib.culling_collision` | `source/EterLib/CullingManager.cpp`, `CollisionData.cpp`, `GrpCollisionObject.cpp`, `AttributeData.cpp`, `AttributeInstance.cpp`, `lineintersect_utils.cpp`, `source/SphereLib/*.cpp` | Frustum culling, sphere trees, collision shapes, height attributes | missing |  |  |
| `engine.lib.lights_sky` | `source/EterLib/GrpLightManager.cpp`, `SkyBox.cpp`, `LensFlare.cpp`, `EnvironmentMap.cpp`, `ScreenFilter.cpp` | Lights, sky box, lens flare, environment maps, screen filters | missing |  |  |
| `engine.lib.decals` | `source/EterLib/Decal.cpp`, `source/GameLib/TerrainDecal.cpp` | Decals on the ground (target circles, shadows) | missing |  |  |
| `engine.lib.input` | `source/EterLib/Input.cpp`, `IME.cpp`, `MSWindow.cpp`, `MSApplication.cpp` | Keyboard, mouse and text input, the window and message loop | missing |  |  |
| `engine.lib.net` | `source/EterLib/NetStream.cpp`, `NetDevice.cpp`, `NetAddress.cpp`, `NetPacketHeaderMap.cpp`, `NetDatagram*.cpp` | The TCP stream: buffering, the header map that sizes each record, TEA boundaries | missing |  |  |
| `engine.grn.models` | `source/EterGrnLib/Model.cpp`, `Mesh.cpp`, `Material.cpp`, `Thing.cpp`, `ThingInstance.cpp`, `Util.cpp` | Granny models, meshes, materials | missing |  |  |
| `engine.grn.instances` | `source/EterGrnLib/ModelInstance*.cpp`, `LODController.cpp` | Skinning, the per-frame update, rendering, collision of model instances, LOD | missing |  |  |
| `engine.grn.motion` | `source/EterGrnLib/Motion.cpp`, `ModelInstanceMotion.cpp` | Granny animations: playback, blending, the motion clock | missing |  |  |
| `engine.effect.data` | `source/EffectLib/EffectData.cpp`, `EffectElementBase.cpp`, `EmitterProperty.cpp`, `ParticleProperty.cpp`, `ParticleSystemData.cpp`, `SimpleLightData.cpp`, `Type.cpp` | The `.mse` effect script format | missing |  |  |
| `engine.effect.instances` | `source/EffectLib/EffectInstance.cpp`, `EffectElementBaseInstance.cpp`, `EffectMesh*.cpp`, `ParticleInstance.cpp`, `ParticleSystemInstance.cpp`, `SimpleLightInstance.cpp`, `FrameController.cpp`, `EffectUpdateDecorator.cpp` | Running effects: particles, meshes, lights, frame timing | missing |  |  |
| `engine.effect.manager` | `source/EffectLib/EffectManager.cpp` | Registering, creating and attaching effects by CRC | missing |  |  |
| `engine.sound` | `source/MilesLib/*.cpp` | 2D, 3D and streamed sound, the `.mss` sound scripts, volume and distance | missing |  |  |
| `engine.terrain` | `source/PRTerrainLib/*.cpp`, `source/GameLib/AreaTerrain.cpp`, `TerrainPatch.cpp`, `TerrainQuadtree.cpp` | Height maps, texture sets and splats, terrain patches | missing |  |  |
| `engine.map.outdoor` | `source/GameLib/MapOutdoor*.cpp`, `MapBase.cpp`, `MapManager.cpp`, `MapUtil.cpp`, `MapType.cpp` | Outdoor maps: loading by sector, quadtree, render passes, water, character shadows | missing |  |  |
| `engine.map.areas` | `source/GameLib/Area.cpp`, `AreaLoaderThread.cpp`, `DungeonBlock.cpp`, `MonsterAreaInfo.cpp` | Area objects, dungeon blocks, monster areas | missing |  |  |
| `engine.map.weather` | `source/GameLib/SnowEnvironment.cpp`, `SnowParticle.cpp` | Snow and the environment settings of a map | missing |  |  |
| `engine.trees` | `source/SpeedTreeLib/*.cpp` | SpeedTree trees and grass: wind, LOD, rendering | missing |  |  |
| `engine.property` | `source/GameLib/Property.cpp`, `PropertyLoader.cpp`, `PropertyManager.cpp` | Map object properties (`.prb`, `.prt`, `.pre`, `.prd`) | missing |  |  |
| `engine.race.data` | `source/GameLib/RaceData.cpp`, `RaceDataFile.cpp`, `RaceManager.cpp`, `RaceMotionData.cpp` | Race data: `.msm`, `.msa` motion scripts, attach and hit data, the motion events | missing |  |  |
| `engine.actor.motion` | `source/GameLib/ActorInstanceMotion.cpp`, `ActorInstanceMotionEvent.cpp`, `ActorInstanceBlend.cpp`, `source/UserInterface/InstanceBaseMotion.cpp` | Actor motion queues, combo timing, motion events (sounds, effects, fly, hit) | missing |  |  |
| `engine.actor.battle` | `source/GameLib/ActorInstanceBattle.cpp`, `ActorInstanceCollisionDetection.cpp`, `ActorInstanceWeaponTrace.cpp`, `WeaponTrace.cpp`, `source/UserInterface/InstanceBaseBattle.cpp` | Attacks: combo input, hit detection, knockback, the CG_ATTACK on a hit | missing |  |  |
| `engine.actor.movement` | `source/GameLib/ActorInstancePosition.cpp`, `ActorInstanceRotation.cpp`, `ActorInstanceSync.cpp`, `PhysicsObject.cpp`, `source/UserInterface/InstanceBaseMovement.cpp` | Walking, rotation, position sync, physics pushes | missing |  |  |
| `engine.actor.attach_render` | `source/GameLib/ActorInstance.cpp`, `ActorInstanceAttach.cpp`, `ActorInstanceData.cpp`, `ActorInstanceRender.cpp`, `ActorInstanceEvent.cpp`, `source/UserInterface/InstanceBase.cpp`, `InstanceBaseEffect.cpp`, `InstanceBaseEvent.cpp`, `InstanceBaseTransform.cpp` | Parts and attachments (weapon, hair, sash, costume), affect effects, emotions, transformations | missing |  |  |
| `engine.fly` | `source/GameLib/ActorInstanceFly.cpp`, `FlyingData.cpp`, `FlyingInstance.cpp`, `FlyingObjectManager.cpp`, `FlyTarget.cpp`, `FlyTrace.cpp` | Projectiles and their traces | missing |  |  |
| `engine.items` | `source/GameLib/ItemData.cpp`, `ItemManager.cpp` | `item_proto` and item list loading, item models and icons | missing |  |  |
| `engine.events` | `source/GameLib/GameEventManager.cpp`, `GameUtil.cpp`, `GameType.cpp` | Game event dispatch and helpers | missing |  |  |
| `engine.actor_manager` | `source/UserInterface/NetworkActorManager.cpp`, `AbstractCharacterManager.h` | Actors appearing, moving and leaving from server records, the visible range | missing |  |  |
| `engine.guild_marks` | `source/UserInterface/MarkManager.cpp`, `MarkImage.cpp`, `GuildMarkDownloader.cpp`, `GuildMarkUploader.cpp` | Guild marks and symbols: download, upload, the mark atlas | missing |  |  |
| `engine.connect` | `source/UserInterface/AccountConnector.cpp`, `ServerStateChecker.cpp` | The auth connection and the channel state probe | missing |  |  |
| `engine.text_filter` | `source/UserInterface/InsultChecker.cpp`, `Locale.cpp` | The insult filter and locale loading | missing |  |  |
| `engine.app` | `source/UserInterface/UserInterface.cpp`, `PythonApplication*.cpp`, `MovieMan.cpp` | Startup, the main loop, frame pacing, intro movies | missing |  |  |
| `engine.python_runtime` | `source/ScriptLib/PythonLauncher.cpp`, `PythonMarshal.cpp`, `PythonUtils.cpp`, `Resource.cpp` | Running the root pack's Python and loading compiled modules | missing |  |  |
| `engine.platform` | `source/UserInterface/Discord.h`, `ProcessCRC.cpp`, `ProcessScanner.cpp`, `CheckLatestFiles.cpp`, `source/CWebBrowser/` | Windows-only services: Discord presence, the process and file checks, the embedded browser | missing |  |  |
