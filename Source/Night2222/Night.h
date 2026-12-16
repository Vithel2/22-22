#pragma once
#include "CoreMinimal.h"
#include "GameFramework/Character.h"
#include "GameFramework/GameModeBase.h"
#include "GameFramework/HUD.h"
#include "GameFramework/PlayerController.h"
#include "Motion.h"
#include "Night.generated.h"

UCLASS()
class ANightMode : public AGameModeBase
{
    GENERATED_BODY()
public:
    ANightMode();
    virtual void InitGame(const FString&,const FString&,FString&) override;
    UPROPERTY() TObjectPtr<UStaticMesh> BlockMesh;
    UPROPERTY() TObjectPtr<AActor> Door;
    UPROPERTY() TObjectPtr<class UPointLightComponent> RoomLight;
    bool Open=false;
    void Use(AActor* Target);
};

UCLASS()
class ANightWalker : public ACharacter
{
    GENERATED_BODY()
public:
    ANightWalker();
    virtual void SetupPlayerInputComponent(UInputComponent* Input) override;
    virtual void CalcCamera(float Delta,FMinimalViewInfo& Out) override;
    virtual void OnStartCrouch(float Adjust,float Scaled) override;
    virtual void OnEndCrouch(float Adjust,float Scaled) override;
    void Forward(float V);
    void Side(float V);
    void LookX(float V);
    void LookY(float V);
    void Run();
    void Walk();
    void Duck();
    void Stand();
    void Interact();
    void Phone();
    void Torch();
    void Drain();
    AActor* Focus() const;
    UPROPERTY() TObjectPtr<class UCameraComponent> Eyes;
    UPROPERTY() TObjectPtr<class USpotLightComponent> Lamp;
    NightMotion::View View;
    bool Running=false, Raised=false, Bob=true, Invert=false;
    float Sens=1.f, Battery=100.f, DrainRate=1.f;
    FTimerHandle BatteryTimer;
};

enum class EPanel : uint8 { Title, Level, Options, Play, Pause };

UCLASS()
class ANightController : public APlayerController
{
    GENERATED_BODY()
public:
    virtual void BeginPlay() override;
    virtual void SetupInputComponent() override;
    EPanel Panel=EPanel::Title, ParentPanel=EPanel::Title;
    int32 Row=0;
    int32 Values[9]={100,10,1,0,1,100,0,0,1};
    void Apply(bool Save);
    void Show(EPanel Next);
    void Back();
    void Up();
    void Down();
    void Left();
    void Right();
    void Enter();
    void Click();
    void Change(int32 Step);
    int32 Count() const;
    FString Label(int32 Index) const;
};

UCLASS()
class ANightHUD : public AHUD
{
    GENERATED_BODY()
public:
    virtual void DrawHUD() override;
    int32 Hover=-1;
    FVector2D LastMouse=FVector2D(-1,-1);
    double SampleStart=0;
    int32 Frames=0;
    FString Counter;
};
