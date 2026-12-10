export type AdminRoleSlug =
  | "super_admin"
  | "admin"
  | "content_manager"
  | "fitness_trainer"
  | "support_manager"
  | "analyst";

export type PermissionKey =
  | "analytics.read"
  | "users.read"
  | "users.write"
  | "exercises.read"
  | "exercises.write"
  | "media.write"
  | "programs.read"
  | "programs.write"
  | "nutrition.write"
  | "ai.write"
  | "cms.write"
  | "notifications.write"
  | "billing.write"
  | "settings.write"
  | "admin.manage";

export interface AdminUserRecord {
  id: string;
  email: string;
  fullName: string;
  passwordHash: string;
  role: AdminRoleSlug;
  isActive: boolean;
  lastLoginAt: string | null;
  createdAt: string;
}

export interface AppUserRecord {
  id: string;
  fullName: string;
  email: string;
  fitnessLevel: "beginner" | "intermediate" | "advanced";
  preferredLocation: "home" | "gym" | "both" | "outdoor";
  primaryGoal: string;
  accountStatus: "active" | "restricted" | "deactivated";
  subscriptionTier: "free" | "premium";
  workoutsCompleted: number;
  currentStreak: number;
  joinedAt: string;
  isDemoData: boolean;
}

export interface ExerciseRecord {
  id: string;
  slug: string;
  name: string;
  nameHi: string;
  description: string;
  category: string;
  environment: "home" | "gym" | "both";
  difficulty: "beginner" | "intermediate" | "advanced";
  primaryMuscle: string;
  secondaryMuscles: string[];
  equipment: string[];
  defaultSets: number;
  defaultReps: string;
  restDurationSec: number;
  instructions: string[];
  commonMistakes: string[];
  contraindications: string;
  alternatives: string[];
  thumbnailUrl: string;
  isPremium: boolean;
  isPublished: boolean;
  updatedAt: string;
}

export interface ExerciseMediaRecord {
  id: string;
  exerciseId: string;
  exerciseName: string;
  mediaStyle: "real_human" | "3d_character" | "muscle_highlight";
  characterGender: "male" | "female" | "neutral";
  cameraAngle: "front" | "side" | "360";
  assetType: "mp4" | "webm" | "glb" | "image";
  qualityTier: "sd" | "hd" | "uhd";
  url: string;
  isVerifiedBiomechanics: boolean;
  isEnabled: boolean;
  updatedAt: string;
}

export interface ProgramDay {
  dayNumber: number;
  title: string;
  isRestDay: boolean;
  exerciseIds: string[];
}

export interface WorkoutProgramRecord {
  id: string;
  slug: string;
  title: string;
  titleHi: string;
  description: string;
  goal: string;
  environment: "home" | "gym" | "both";
  difficulty: "beginner" | "intermediate" | "advanced";
  durationDays: number;
  daysPerWeek: number;
  sessionMinutes: number;
  isPremium: boolean;
  isPublished: boolean;
  days: ProgramDay[];
}

export interface FoodRecord {
  id: string;
  name: string;
  nameHi: string;
  category: string;
  isIndianStaple: boolean;
  dietTags: string[];
  servingLabel: string;
  servingGrams: number;
  caloriesKcal: number;
  proteinG: number;
  carbsG: number;
  fatG: number;
  fiberG: number;
  sourceReference: string;
  isVerified: boolean;
}

export interface ChallengeRecord {
  id: string;
  slug: string;
  title: string;
  titleHi: string;
  description: string;
  durationDays: 7 | 14 | 30 | 60 | 90;
  category: string;
  badgeName: string;
  taskSummary: string;
  completionRule: string;
  isPremium: boolean;
  isPublished: boolean;
}

export interface CmsContentRecord {
  id: string;
  slug: string;
  contentType: "banner" | "tip" | "quote" | "article" | "faq" | "policy" | "announcement";
  title: string;
  titleHi: string;
  body: string;
  isPublished: boolean;
  updatedAt: string;
}

export interface NotificationRecord {
  id: string;
  title: string;
  body: string;
  targetAudience: "all" | "free" | "premium" | "beginners" | "inactive";
  scheduledFor: string | null;
  status: "draft" | "scheduled" | "sent";
  createdAt: string;
}

export interface SubscriptionPlanRecord {
  id: string;
  code: string;
  name: string;
  billingPeriod: "free" | "monthly" | "annual" | "one_time";
  priceAmount: number;
  currency: string;
  features: string[];
  isActive: boolean;
}

export interface CouponRecord {
  id: string;
  code: string;
  discountPercent: number;
  maxRedemptions: number;
  redeemedCount: number;
  isActive: boolean;
}

export interface AiSettingsRecord {
  provider: string;
  modelName: string;
  systemInstructions: string;
  safetyInstructions: string;
  dailyFreeLimit: number;
  dailyPremiumLimit: number;
  isCoachEnabled: boolean;
  isFoodPhotoEnabled: boolean;
  apiKeyConfigured: boolean;
}

export interface GeneralSettingsRecord {
  appName: string;
  tagline: string;
  contactEmail: string;
  primaryBg: string;
  primaryAccent: string;
  secondaryAccent: string;
  highlight: string;
  supportedLanguages: string[];
  currency: string;
  timeZone: string;
  maintenanceMode: boolean;
  privacyPolicy: string;
  termsAndConditions: string;
}

export interface AuditLogRecord {
  id: string;
  adminEmail: string;
  action: string;
  entityType: string;
  entityId: string;
  details: string;
  createdAt: string;
}

export interface AdminDatabaseState {
  adminUsers: AdminUserRecord[];
  users: AppUserRecord[];
  exercises: ExerciseRecord[];
  mediaAssets: ExerciseMediaRecord[];
  programs: WorkoutProgramRecord[];
  foods: FoodRecord[];
  challenges: ChallengeRecord[];
  cmsPages: CmsContentRecord[];
  notifications: NotificationRecord[];
  subscriptionPlans: SubscriptionPlanRecord[];
  coupons: CouponRecord[];
  aiSettings: AiSettingsRecord;
  generalSettings: GeneralSettingsRecord;
  auditLogs: AuditLogRecord[];
}
