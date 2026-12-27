using UnrealBuildTool;
using System.Collections.Generic;

public class FRONTLINETarget : TargetRules
{
    public FRONTLINETarget(TargetInfo Target) : base(Target)
    {
        Type = TargetType.Game;
        ExtraModuleNames.Add("FRONTLINE");
    }
}
