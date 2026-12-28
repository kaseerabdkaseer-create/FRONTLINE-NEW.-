using UnrealBuildTool;
using System.Collections.Generic;

public class FRONTLINEEditorTarget : TargetRules
{
    public FRONTLINEEditorTarget(TargetInfo Target) : base(Target)
    {
        Type = TargetType.Editor;
        ExtraModuleNames.Add("FRONTLINE");
    }
}
