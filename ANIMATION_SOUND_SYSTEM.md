# CHOCO CHAOS — Animation and Audio System

Status: implementation specification; animation/audio asset IDs and runtime wiring are still pending. Do not mark these features complete until the assets are uploaded, wired, and checked in Studio.

## Design goals

All animation and audio must be event-driven, reusable, multiplayer-visible where appropriate, and safe to run on both R6 and R15-compatible rigs. Gameplay decisions stay server-authoritative. Clients may play presentation effects, but they must never decide damage, inventory, sales, rewards, or match state.

## 1. Zombie animation profiles

Every generated zombie/boss template should carry a visual profile attribute, separate from combat balance:
- `ChocoAnimationProfile`: Walker, Runner, Heavy, Crawler, Exploder, Boss, or Custom.
- `ChocoSpawnEffect`: Standard, CocoaBurst, SmokePuff, or Portal.
- `ChocoSoundProfile`: Zombie, Runner, Heavy, Crawler, Exploder, or Boss.

Animation clips to author/upload: Idle, Walk, Run, Attack, HitReact, Death, Spawn, and Special. Runners use a faster run cycle; heavy/big creatures use a slower, weightier walk and attack; crawlers use a low locomotion set. The Exploder gets a distinct warning/charge and defeat sequence. Its blast is a stylized, non-realistic visual shockwave and sound cue; any actual gameplay effect remains controlled by server-side combat rules and approved balance config.

Do not derive health, speed, attack damage, radius, cooldown, or wave counts from visual profile names. Those remain in the approved gameplay configs.

## 2. Player weapon animations

Author clips by fictional weapon category, not by individual real-world firearm mechanism:
- Equip / Unequip
- Idle hold
- Aim
- Use / Fire
- Reload (only for weapons that later receive a reload system)
- Hit / melee swing for melee tools

The existing weapon names and combat validation remain unchanged. Animation playback must not bypass server validation or create a client-side damage path. The server remains authoritative for hits and cooldowns.

## 3. Chocolate production

Mixer sequence: idle machine loop, ingredient drop-in, mixing/whisk motion, progress pulse, finished chocolate reveal, and pickup. Play the completion sound only after the server confirms that mixing succeeded. Do not play a success animation on rejected or failed mixing requests.

The mixer station currently exists as a named shop fixture; a dedicated animated machine model still needs to be added to the saved place. The visual pass must preserve the station's current location and all existing map geometry.

## 4. Eating chocolate

Add a server-validated EatChocolate request that consumes one item from the player's actual match inventory before any animation or sound is played. On success, play the character eating animation, a small chocolate bite/vanish effect, and a short playful "yum yum yum" voice/sound. On failure, do not play the success effect. Apply a short server-side cooldown to prevent spam. The exact sound should be an original/appropriately licensed asset, not a copied cartoon recording.

## 5. NPC customer lifecycle

Customers should use pathfinding and matching locomotion clips:
Spawn/Enter → Walk to display → Browse/Idle → Walk to checkout → Receive chocolate → Eat/Happy reaction → Exit/Despawn.

The sale/payout happens only after the server confirms the purchase. The eating animation and yum sound happen only after that success. Customer spawn interval and active-customer cap remain unset until approved values are supplied. Do not make the NPC spawner appear enabled while its config or rig is missing.

## 6. Day/night presentation

Keep the existing five-minute day / five-minute night gameplay schedule. Add smooth, replicated lighting transitions:
- Day: warm sunlight, clear visibility, calm town ambience.
- Sunset: gradual warm shift, long shadows, shop lights begin to glow.
- Night: cooler/darker lighting, moonlight, atmospheric fog, street lamps and shop windows lit.
- Blood Moon: red-tinted atmosphere and distinct ambience on the configured five-day cadence.
- Boss Night: additional distant boss ambience and visual cues on the configured ten-day cadence.
- Sunrise: gradual return to daylight and a sunrise ambience cue.

Lighting changes are cosmetic only. They must not alter damage, zombie stats, movement, or survival timing.

## 7. Sound event catalogue

Use one centralized sound registry with configurable Roblox asset IDs and volume/rolloff settings. Required events:
- Zombie: spawn, footsteps, idle groan, chase, attack, hit, defeat, special/exploder warning, special burst.
- Weapons: equip, use/fire, melee swing, impact, reload where applicable.
- Production: ingredient drop, mixer start/loop, mixer finish, chocolate pickup, stock restock.
- Shop/NPC: door bell, customer footsteps, browse, order, purchase, eating/yum, happy reaction, leave.
- World: day ambience, sunset, night ambience, blood moon, boss night, sunrise, lamps.
- UI: button, panel open/close, purchase success/failure, warning.

Audio should be spatial for world/NPC/weapon events, with distance rolloff and rate limits. Avoid looping one-shots, overlapping repeated sounds, or excessive simultaneous emitters. Add a user master-audio setting and respect it for every client-side sound.

## 8. Required asset work and acceptance checks

Animation clips must be authored in Roblox Animation Editor and published to an account/group that owns the experience. Record each resulting `rbxassetid://...` in the central config. Audio clips must likewise be uploaded/approved and have their IDs recorded. Never invent IDs or point at random public assets.

Acceptance checks (after owner authorizes Studio testing):
1. Each zombie profile visibly uses its correct idle and locomotion clips.
2. Attack, hit, death, and special clips do not get stuck or override one another.
3. Big/fast/crawler profiles are visually distinct without silently changing balance values.
4. Each weapon category plays the correct equip/use animation; the server still validates every hit.
5. Mixer animation and success sound play only after successful server mixing.
6. Eating consumes exactly one owned chocolate; failed requests produce no animation/sound.
7. Customers enter, browse, checkout, eat after confirmed sale, and leave without getting stuck.
8. Day/night, blood moon, boss night, and sunrise transitions blend smoothly and do not change the existing schedule.
9. Master audio off mutes all presentation sounds.
10. No missing animation/audio asset warnings, no duplicate event connections, and no significant frame-rate regression.

## Implementation order

1. Central animation/audio registry and presentation event service.
2. Day/night lighting and ambience.
3. Zombie locomotion, profile clips, spawn/defeat presentation.
4. Player weapon equip/use animations.
5. Mixer sequence and success feedback.
6. Server-validated chocolate eating.
7. Customer lifecycle and reactions.
8. Audio polish, master-volume integration, and performance pass.

Do not claim this feature set is complete based on this document alone. The existing project currently has zombie pathfinding, server-validated weapon hits, server-side chocolate mixing, customer pathfinding/purchase flow, and the day/night timer, but the animation/audio assets and full presentation wiring are still outstanding.


## 11. Ambient world and hub-interface motion

A small client-side presentation layer now animates only world parts explicitly tagged with `ChocoAmbientMotion`:
- `Float`: subtle vertical motion for decorative candy and ingredient props.
- `Pulse`: gentle transparency and attached-light brightness variation for lobby bulbs and jewels.
- `Spin`: restrained rotation for approved decorative objects.

The motion is cosmetic, client-local, and amplitude-clamped. It does not move gameplay objects, zombie rigs, weapons, shop stock, salvage props, or physics assemblies unless they are explicitly tagged. Existing zombie/customer/weapon animation controllers remain separate.

The hub GUI refinement adds hover/press feedback, panel entrance scaling, a soft panel blur, and matching cocoa/gold gradients. It preserves existing navigation and action handlers. It does not create animation asset IDs; zombie/customer/weapon animation clips still require authored and owner-published Roblox animation assets recorded in `PresentationConfig.luau`.

Acceptance: verify the UI with mouse and touch; close every panel and confirm blur returns to zero; inspect ambient parts for stable base positions and no visible jitter; ensure decorative motion causes no gameplay or mobile performance regressions.


The gameplay HUD refinement also styles the in-match status panel, active boosts, consumable hotbar, six-slot carry bar, shop and leaderboard screens. It adds small button interactions, panel entrance motion and viewport-aware scaling, without taking ownership of the existing shop, leaderboard or consumable actions.


## 12. Procedural profile animation and HUD feedback — 2026-11-22

The client presentation fallbacks now have more profile-specific motion when no published clip is configured:
- Walker: uneven, relaxed shamble with small head turns and an idle breathing sway.
- Runner: quicker alternating stride, stronger arm pump and a slight forward lean.
- Heavy/Boss: slower, heavier steps and broader shoulder movement.
- Crawler: lowered forward posture and a distinct asymmetrical arm/leg rhythm.
- Exploder: lifted arms with a subtle idle pulse; the actual gameplay special remains server-controlled.
- Customers: per-NPC phase offsets, walking, look-around idle/browse, eating and happy reactions.
- Held fantasy Tools: low-amplitude idle sway and movement bob while equipped; the existing cosmetic use flash/recoil remains visual only.

The match health bar now interpolates between values and briefly pulses the status panel on damage. Zombie overhead health bars also tween their fill instead of snapping.

The ambient prop controller additionally supports `Sway` for foliage. All ambient motion is client-local and limited to explicitly tagged decorative parts; it must not affect collisions, pathfinding, combat or economy.

### Additional acceptance checks

1. Run `ConfigureCreaturePresentationProfiles.luau` after generating the rigs and confirm every generated zombie/boss has a profile attribute.
2. Spawn Walker, Runner, Heavy, Crawler, Exploder and Boss templates; verify each fallback is visually distinct and transitions back to locomotion after actions.
3. Spawn multiple customers and confirm their idle/look-around cycles are not synchronized.
4. Equip different fantasy Tool classes while standing and moving; verify sway is subtle and does not interfere with custom animation tracks.
5. Take damage and confirm the health bar eases to the new value and the panel returns to normal scale/color; confirm healing does not play a damage pulse.
6. Confirm overhead zombie bars interpolate without excessive tween creation or visible lag.
7. Verify Sway/Float/Pulse/Spin props remain at their authored positions on all clients and do not alter server physics.

These are procedural fallbacks and presentation tweens. They do not populate blank asset IDs in `PresentationConfig.luau`; owner-authored, published clips and approved audio remain a separate art task.

## 13. Zombie spawn, locomotion and attack presentation — 2026-11-24

The existing profile presentation client was extended with a readable spawn reveal (spawn pulse, brief local transparency reveal and fading Highlight), profile-specific procedural locomotion, a staged attack wind-up/strike/recovery, hit flash/recoil, and a procedural death slump when no published death clip is assigned. The attack animation is signalled by the server; damage is delayed until the strike frame and is applied only if the target remains valid and in range at the hit check.

Animation clip IDs remain blank in `PresentationConfig.luau`, so these are procedural fallbacks, not uploaded animation clips. Do not claim authored Roblox Animation assets exist until the owner publishes them and assigns their IDs.

The server spawning service now expects all five explicit combat attributes on a template: `MaxHealth`, `MoveSpeed`, `AttackDamage`, `AttackRange` and `AttackCooldown`. No values or zombie-wave schedules were invented. `ZombieWaveConfig.Waves` is still empty, so actual night spawning remains blocked until the owner approves the day/difficulty schedule and configures each selected template.

Run `studio/ConfigureCreaturePresentationProfiles.luau` after `studio/GenerateCreatureRigTemplates.luau` to assign animation profiles and default Vacuum eligibility. Run `studio/ValidateZombieAndBagSystems.luau` to inspect templates, bag tools, profile attributes, wave entries and source mappings.

