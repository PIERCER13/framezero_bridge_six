/**
 * @framezero/bridge-types v2.3.0
 * Official TypeScript / TypeScript-to-Lua (TSTL) definitions for framezero_bridge.
 * Platforms: ZexM · AmericasM (ASX) · VI:MP 0.4+ · FasterMP (XEL) · Standalone
 */

export type FramezeroPlatform = 'zexm' | 'americasm' | 'vimp' | 'fastermp' | 'standalone';
export type FramezeroLocale = 'en' | 'pt' | 'pl' | 'fr' | 'es';
export type FramezeroNotifyType = 'info' | 'success' | 'warning' | 'error';
export type FramezeroAccount = 'cash' | 'bank' | 'dirty';

export interface Vec3 { x: number; y: number; z: number; }
export interface Vec4 extends Vec3 { heading: number; }

export interface LeonidaHospital {
  name: string;
  region: string;
  x: number;
  y: number;
  z: number;
}

export interface LeonidaData {
  Hospitals: LeonidaHospital[];
  Weathers: string[];
  Landmarks: Record<string, [number, number][]>;
}

export interface ZoneOptions {
  minZ?: number;
  maxZ?: number;
  data?: Record<string, unknown>;
  onEnter?: (id: string, data: Record<string, unknown>) => void;
  onExit?: (id: string, data: Record<string, unknown>) => void;
}

export interface PlayerPersistState extends Vec4 {
  health: number;
  armor: number;
  model: number;
  updatedAt?: number;
}

export interface FramezeroBridgeExports {
  // Platform & i18n
  GetPlatform(): FramezeroPlatform;
  GetLocale(): FramezeroLocale;
  SetLocale(code: FramezeroLocale): FramezeroLocale;
  GetSupportedLocales(): FramezeroLocale[];
  L(key: string, ...args: unknown[]): string;
  GetOfficialSpawn(): Vec4 & { label: string };
  SetPvP(enabled: boolean): boolean;

  // Economy & Inventory
  GetMoney(src: number, account?: FramezeroAccount): number;
  AddMoney(src: number, account: FramezeroAccount, amount: number, reason?: string): boolean;
  RemoveMoney(src: number, account: FramezeroAccount, amount: number, reason?: string): boolean;
  AddItem(src: number, item: string, count?: number, metadata?: Record<string, unknown>): boolean;
  RemoveItem(src: number, item: string, count?: number): boolean;
  SetJob(src: number, job: string, grade?: number): boolean;

  // Notifications & World
  Notify(srcOrMsg: number | string, msgOrType?: string, kind?: FramezeroNotifyType): void;
  AllowTeleport(src: number, x: number, y: number, z: number, durationMs?: number): boolean;
  SetWorldWeather(weather: string, transitionSec?: number): boolean;
  SetWorldTime(hour: number, minute?: number): boolean;

  // Leonida Data
  GetLeonidaData(): LeonidaData;
  GetWeathers(): string[];
  GetHospitals(): LeonidaHospital[];
  GetLandmarks(kind?: string): Record<string, [number, number][]> | [number, number][];

  // PolyZone
  CreatePolyZone(id: string, points: Vec3[], opts?: ZoneOptions): boolean;
  CreateCircleZone(id: string, center: Vec3, radius: number, opts?: ZoneOptions): boolean;
  RemoveZone(id: string): boolean;
  IsPointInZone(id: string, x: number, y: number, z?: number): boolean;
  GetZonesAtPoint(x: number, y: number, z?: number): string[];

  // Spectate & Persistence
  StartSpectate(targetSrc: number): boolean;
  StopSpectate(): boolean;
  IsSpectating(): boolean;
  GetLastPosition(src: number): PlayerPersistState;
  GetCachedLastPosition(): PlayerPersistState;

  // IPL & Interiors
  RequestIPL(name: string): boolean;
  RemoveIPL(name: string): boolean;
  IsIPLActive(name: string): boolean;
  GetInteriors(): Record<string, unknown>;

  // Inputs & Doors
  GetInputs(): Record<string, number>;
  GetInputControl(name: string): number | undefined;
  IsInputJustPressed(name: string | number): boolean;
  RegisterVimpDoor(id: string | number, def: { kind?: 'single' | 'double' | 'sliding' | 'rolling'; model?: number | string; coords?: Vec3; locked?: boolean }): boolean;
  SetVimpDoorLocked(id: string | number, locked: boolean): boolean;

  // GTA VI Official Catalogs (327 Vehicles, 88 Weapons, 15 Ammo, 36 Colors, 212 Peds)
  GetVehicleCatalog(category?: string, sellableOnly?: boolean): Array<{ model: string; name: string; make: string; year: number; class: string; category: string; price: number; seats: number; speed: number; sellable: boolean }>;
  GetVehicleInfo(model: string): { model: string; name: string; make: string; year: number; class: string; category: string; price: number; seats: number; speed: number; sellable: boolean } | undefined;
  GetWeaponCatalog(category?: string): Array<{ id: string; label: string; category: string; spec: string; model: string; ammo: string; weight: number; clip: number; price: number }>;
  GetWeaponInfo(id: string): { id: string; label: string; category: string; spec: string; model: string; ammo: string; weight: number; clip: number; price: number } | undefined;
  GetAmmoCatalog(): Array<{ id: string; label: string; weight: number; box: number; price: number }>;
  GetColorCatalog(): Array<{ id: number; name: string; hex: string }>;
  GetPedCatalog(category?: string): Record<string, string[]> | string[];
}

declare global {
  const exports: {
    framezero_bridge: FramezeroBridgeExports;
    [resourceName: string]: Record<string, (...args: unknown[]) => unknown>;
  };
}
