using UnrealBuildTool;
public class Night2222 : ModuleRules
{
    public Night2222(ReadOnlyTargetRules Target) : base(Target)
    {
        PCHUsage = PCHUsageMode.UseExplicitOrSharedPCHs;
        PublicDependencyModuleNames.AddRange(new[] {"Core","CoreUObject","Engine","InputCore","PhysicsCore"});
    }
}
