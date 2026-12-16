#include "Night.h"
#include "Camera/CameraComponent.h"
#include "Components/InputComponent.h"
#include "Engine/Canvas.h"
#include "Engine/Engine.h"
#include "Engine/World.h"
#include "GameFramework/GameUserSettings.h"
#include "Kismet/GameplayStatics.h"
#include "Kismet/KismetSystemLibrary.h"
#include "Misc/ConfigCacheIni.h"

namespace
{
struct FOption2222 {const TCHAR* Key; const TCHAR* Name; int Min,Max,Step;};
constexpr FOption2222 Choices[]={
    {TEXT("Fov"),TEXT("Угол обзора"),80,115,5},
    {TEXT("Sensitivity"),TEXT("Чувствительность"),1,30,1},
    {TEXT("Bob"),TEXT("Покачивание"),0,1,1},
    {TEXT("Invert"),TEXT("Инверсия Y"),0,1,1},
    {TEXT("Quality"),TEXT("Качество"),0,3,1},
    {TEXT("Scale"),TEXT("Масштаб рендера"),50,100,5},
    {TEXT("Limit"),TEXT("Лимит FPS"),0,4,1},
    {TEXT("Sync"),TEXT("VSync"),0,1,1},
    {TEXT("Counter"),TEXT("Счётчик FPS"),0,1,1}
};
constexpr int Caps[]={0,30,60,90,120};
constexpr auto Section=TEXT("Night2222.Options");
}
void ANightController::BeginPlay()
{
    Super::BeginPlay();
    for(int I=0;I<9;++I)
    {
        const auto& C=Choices[I];
        GConfig->GetInt(Section,C.Key,Values[I],GGameUserSettingsIni);
        Values[I]=FMath::Clamp(Values[I],C.Min,C.Max);
    }
    Apply(false);
    Show(EPanel::Title);
}
void ANightController::SetupInputComponent()
{
    Super::SetupInputComponent();
    auto Bind=[this](FKey Key,void (ANightController::*Fn)())
    {
        InputComponent->BindKey(Key,IE_Pressed,this,Fn).bExecuteWhenPaused=true;
    };
    Bind(EKeys::Escape,&ANightController::Back);
    Bind(EKeys::P,&ANightController::Back);
    Bind(EKeys::Up,&ANightController::Up);
    Bind(EKeys::Down,&ANightController::Down);
    Bind(EKeys::Left,&ANightController::Left);
    Bind(EKeys::Right,&ANightController::Right);
    Bind(EKeys::Enter,&ANightController::Enter);
    Bind(EKeys::LeftMouseButton,&ANightController::Click);
}
void ANightController::Apply(bool Save)
{
    if(auto* PlayerBody=Cast<ANightWalker>(GetPawn()))
    {
        PlayerBody->Eyes->SetFieldOfView(Values[0]);
        PlayerBody->Sens=Values[1]*.1f;
        PlayerBody->Bob=Values[2]!=0;
        PlayerBody->Invert=Values[3]!=0;
    }
    if(auto* Settings=GEngine->GetGameUserSettings())
    {
        Settings->SetOverallScalabilityLevel(Values[4]);
        Settings->SetResolutionScaleValueEx(float(Values[5]));
        Settings->SetFrameRateLimit(float(Caps[Values[6]]));
        Settings->SetVSyncEnabled(Values[7]!=0);
        Settings->ApplyNonResolutionSettings();
        if(Save) Settings->SaveSettings();
    }
    if(Save)
    {
        for(int I=0;I<9;++I) GConfig->SetInt(Section,Choices[I].Key,Values[I],GGameUserSettingsIni);
        GConfig->Flush(false,GGameUserSettingsIni);
    }
}
void ANightController::Show(EPanel Next)
{
    if(Next==EPanel::Options) ParentPanel=Panel;
    Panel=Next;
    Row=0;
    const bool Menu=Next!=EPanel::Play;
    if(Menu)
    {
        if(auto* Body=Cast<ANightWalker>(GetPawn())){ Body->Walk(); Body->Stand(); }
        SetInputMode(FInputModeGameAndUI().SetHideCursorDuringCapture(false));
    }
    else SetInputMode(FInputModeGameOnly());
    bShowMouseCursor=Menu;
    UGameplayStatics::SetGamePaused(this,Menu);
}
int32 ANightController::Count() const
{
    switch(Panel)
    {
        case EPanel::Level:return 4;
        case EPanel::Options:return 10;
        case EPanel::Play:return 0;
        default:return 3;
    }
}
FString ANightController::Label(int32 I) const
{
    if(Panel==EPanel::Level)
    {
        static const TCHAR* Levels[]={TEXT("Лёгкая"),TEXT("Обычная"),TEXT("Сложная"),TEXT("Назад")};
        return Levels[I];
    }
    if(Panel!=EPanel::Options)
    {
        if(I==1) return TEXT("Настройки");
        if(Panel==EPanel::Title) return I==0?TEXT("Играть"):TEXT("Выход");
        return I==0?TEXT("Продолжить"):TEXT("В главное меню");
    }
    if(I==9) return TEXT("Сохранить и вернуться");
    int V=Values[I];
    FString S=FString::FromInt(V);
    if(Choices[I].Max==1) S=V?TEXT("Вкл"):TEXT("Выкл");
    if(I==1) S=FString::Printf(TEXT("%.1f"),V*.1);
    if(I==4)
    {
        static const TCHAR* Names[]={TEXT("Низкое"),TEXT("Среднее"),TEXT("Высокое"),TEXT("Ультра")};
        S=Names[V];
    }
    if(I==5) S+=TEXT("%");
    if(I==6) S=V?FString::FromInt(Caps[V]):FString(TEXT("Без лимита"));
    return FString(Choices[I].Name)+TEXT("     <  ")+S+TEXT("  >");
}
void ANightController::Back()
{
    switch(Panel)
    {
    case EPanel::Play:Show(EPanel::Pause);break;
    case EPanel::Pause:Show(EPanel::Play);break;
    case EPanel::Options:Apply(true);Show(ParentPanel);break;
    case EPanel::Level:Show(EPanel::Title);break;
    default:break;
    }
}
void ANightController::Up(){ if(Count()) Row=(Row+Count()-1)%Count(); }
void ANightController::Down(){ if(Count()) Row=(Row+1)%Count(); }
void ANightController::Left(){ Change(-1); }
void ANightController::Right(){ Change(1); }
void ANightController::Change(int32 Step)
{
    if(Panel!=EPanel::Options || Row>=9) return;
    const auto& C=Choices[Row];
    int N=Values[Row]+Step*C.Step;
    Values[Row]=N>C.Max?C.Min:N<C.Min?C.Max:N;
}
void ANightController::Click()
{
    if(auto* H=Cast<ANightHUD>(GetHUD()))
        if(H->Hover>=0 && H->Hover<Count()){ Row=H->Hover; Enter(); }
}
void ANightController::Enter()
{
    switch(Panel)
    {
    case EPanel::Title:
        if(Row==2) UKismetSystemLibrary::QuitGame(this,this,EQuitPreference::Quit,false);
        else Show(Row==0?EPanel::Level:EPanel::Options);
        break;
    case EPanel::Level:
        if(Row==3){ Back(); break; }
        if(auto* Body=Cast<ANightWalker>(GetPawn())) Body->DrainRate=Row==0?.7f:Row==1?1.f:1.3f;
        Apply(false);
        Show(EPanel::Play);
        break;
    case EPanel::Pause:
        if(Row==2)
        {
            UGameplayStatics::SetGamePaused(this,false);
            UGameplayStatics::OpenLevel(this,FName(TEXT("/Engine/Maps/Entry")));
        }
        else Show(Row==0?EPanel::Play:EPanel::Options);
        break;
    case EPanel::Options:if(Row==9) Back(); else Right();break;
    default:break;
    }
}

void ANightHUD::DrawHUD()
{
    Super::DrawHUD();
    auto* PC=Cast<ANightController>(PlayerOwner);
    if(!PC || !Canvas) return;
    float W=Canvas->SizeX,H=Canvas->SizeY,S=FMath::Min(W/1280.f,H/720.f);
    const FLinearColor Ink(.006f,.012f,.02f,.91f),Ice(.52f,.85f,.95f),White(.92f,.95f,.97f),Muted(.45f,.55f,.61f);
    auto Box=[&](float X,float Y,float A,float B,FLinearColor C){ DrawRect(C,X*S,Y*S,A*S,B*S); };
    auto TextAt=[&](FString T,float X,float Y,float Size,FLinearColor C)
    { DrawText(T,C,X*S,Y*S,GEngine->GetMediumFont(),Size*S); };
    Hover=-1;
    if(PC->Panel!=EPanel::Play)
    {
        DrawRect(FLinearColor(.002f,.008f,.016f,.48f),0,0,W,H);
        float Top=(H/S-720)*.5f;
        Box(0,0,550,H/S,Ink);
        Box(70,Top+62,32,3,Ice);
        TextAt(TEXT("V I T H E L     /     01"),116,Top+54,1.f,Muted);
        bool Options=PC->Panel==EPanel::Options;
        FString Heading=Options?TEXT("Настройки"):PC->Panel==EPanel::Level?TEXT("Сложность"):
            PC->Panel==EPanel::Pause?TEXT("Пауза"):TEXT("22:22");
        TextAt(Heading,66,Top+89,PC->Panel==EPanel::Title?6.f:3.f,White);
        const float Start=Top+(Options?180:290),Pitch=Options?41:58;
        float X=0,Y=0;
        if(PC->GetMousePosition(X,Y))
        {
            int I=FMath::FloorToInt((Y/S-Start)/Pitch);
            if(X/S>=65 && X/S<530 && I>=0 && I<PC->Count())
            {
                Hover=I;
                if(LastMouse!=FVector2D(X,Y)) PC->Row=I;
            }
            LastMouse=FVector2D(X,Y);
        }
        for(int I=0;I<PC->Count();++I)
        {
            const bool Active=PC->Row==I;
            float Line=Start+Pitch*I;
            if(Active)
            {
                Box(66,Line,445,Pitch-3,FLinearColor(.05f,.14f,.18f,.58f));
                Box(66,Line,3,Pitch-3,Ice);
            }
            TextAt(PC->Label(I),85,Line+(Options?8:12),Options?1.18f:1.6f,Active?Ice:White);
        }
        if(PC->Panel==EPanel::Level) TextAt(TEXT("Кошмар    /    закрыто"),85,Top+538,1.1f,Muted);
        TextAt(TEXT("Стрелки   /   Enter     •     Esc   /   Назад"),70,Top+646,1.f,Muted);
        Frames=0;
        return;
    }
    auto* Body=Cast<ANightWalker>(PC->GetPawn());
    if(!Body) return;
    float CX=W/S*.5f,CY=H/S*.5f;
    Box(CX-1.5f,CY-1.5f,3,3,White);
    Box(38,H/S-53,174,4,Ice);
    TextAt(TEXT("100 HP"),38,H/S-84,1.1f,White);
    if(PC->Values[8])
    {
        double Now=FPlatformTime::Seconds();
        if(Frames==0) SampleStart=Now;
        ++Frames;
        if(Now-SampleStart>=.5)
        {
            double Ms=1000.*(Now-SampleStart)/(Frames-1);
            Counter=FString::Printf(TEXT("%.0f FPS    %.1f ms"),1000./Ms,Ms);
            Frames=0;
        }
        TextAt(Counter,W/S-205,23,1.05f,Ice);
    }
    if(Body->Raised)
    {
        Box(CX-122,CY-216,244,432,Ink);
        Box(CX-98,CY-185,196,2,Ice);
        TextAt(FString::Printf(TEXT("%d %%"),FMath::CeilToInt(Body->Battery)),CX+36,CY-168,1.f,Ice);
        int Minutes=21*60+50+int(GetWorld()->GetTimeSeconds()/60.f);
        TextAt(FString::Printf(TEXT("%02d:%02d"),Minutes/60%24,Minutes%60),CX-84,CY-80,3.8f,White);
        TextAt(TEXT("F    Фонарик"),CX-88,CY+142,1.15f,Ice);
    }
    else if(AActor* Target=Body->Focus())
    {
        if(Target->ActorHasTag(TEXT("Door"))) TextAt(TEXT("[E] Дверь"),CX-45,CY+29,1.1f,White);
        if(Target->ActorHasTag(TEXT("Switch"))) TextAt(TEXT("[E] Свет"),CX-45,CY+29,1.1f,White);
    }
}
