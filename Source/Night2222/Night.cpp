#include "Night.h"
#include "Camera/CameraComponent.h"
#include "Components/CapsuleComponent.h"
#include "Components/InputComponent.h"
#include "Components/PointLightComponent.h"
#include "Components/SpotLightComponent.h"
#include "Components/StaticMeshComponent.h"
#include "Engine/PointLight.h"
#include "Engine/StaticMesh.h"
#include "Engine/StaticMeshActor.h"
#include "Engine/World.h"
#include "GameFramework/CharacterMovementComponent.h"
#include "GameFramework/PlayerStart.h"
#include "Kismet/GameplayStatics.h"
#include "TimerManager.h"
#include "UObject/ConstructorHelpers.h"

IMPLEMENT_PRIMARY_GAME_MODULE(FDefaultGameModuleImpl,Night2222,"Night2222");

ANightMode::ANightMode()
{
    DefaultPawnClass=ANightWalker::StaticClass();
    PlayerControllerClass=ANightController::StaticClass();
    HUDClass=ANightHUD::StaticClass();
    static ConstructorHelpers::FObjectFinder<UStaticMesh> Cube(TEXT("/Engine/BasicShapes/Cube.Cube"));
    BlockMesh=Cube.Object;
}

void ANightMode::InitGame(const FString& Map,const FString& Options,FString& Error)
{
    Super::InitGame(Map,Options,Error);
    UWorld* World=GetWorld();
    World->SpawnActor<APlayerStart>(FVector(0,0,96),FRotator::ZeroRotator);
    auto Block=[&](float X,float Y,float Z,float Length,float Width,float Height)
    {
        auto* Piece=World->SpawnActor<AStaticMeshActor>(FVector(X,Y,Z),FRotator::ZeroRotator);
        auto* Mesh=Piece->GetStaticMeshComponent();
        Mesh->SetMobility(EComponentMobility::Movable);
        Mesh->SetStaticMesh(BlockMesh);
        Mesh->SetWorldScale3D(FVector(Length,Width,Height)/100.);
        Mesh->SetCollisionProfileName(TEXT("BlockAll"));
        Mesh->SetCastShadow(false);
        return Piece;
    };
    // Units in cm. Hall spans x=-300..2700. Side rooms face +Y.
    Block(1200,300,-10,3020,1020,20);
    Block(1200,300,330,3020,1020,20);
    Block(1200,-205,160,3000,10,320);
    Block(1200,805,160,3000,10,320);
    for(int X : {-305,2705}) Block(X,300,160,10,1000,320);
    for(int X : {700,1700}) Block(X,500,160,10,600,320);
    for(int X : {200,1200,2200})
    {
        for(int Sign : {-1,1}) Block(X+Sign*280,200,160,440,10,320);
        Block(X,200,275,120,10,90);
        for(int Sign : {-1,1}) Block(X+Sign*80,-192,140,8,16,280);
    }
    Door=Block(200,200,115,120,8,230);
    Door->Tags.Add(TEXT("Door"));
    Block(315,190,130,16,14,24)->Tags.Add(TEXT("Switch"));
    // Low passage for crouch clearance testing.
    Block(1890,0,225,120,400,190);
    auto Light=[&](int X,int Y,FColor Tint,float Radius)
    {
        auto* Source=World->SpawnActor<APointLight>(FVector(X,Y,260),FRotator::ZeroRotator);
        auto* L=CastChecked<UPointLightComponent>(Source->GetLightComponent());
        L->SetMobility(EComponentMobility::Movable);
        L->SetWorldLocation(FVector(X,Y,260));
        L->SetCastShadows(false);
        L->SetAttenuationRadius(Radius);
        L->SetLightColor(FLinearColor::FromSRGBColor(Tint));
        L->SetIntensity(2600.f);

        return L;
    };
    for(int X : {200,1200,2200})
    {
        Light(X,0,FColor(165,206,255),755);
        auto* L=Light(X,530,FColor(255,195,130),670);
        if(X==200) RoomLight=L;
    }
}

void ANightMode::Use(AActor* Target)
{
    if(Target==Door && Door)
    {
        // Do not close a sliding panel onto the player.
        if(Open)
        {
            FCollisionQueryParams Params;
            Params.AddIgnoredActor(Door);
            if(GetWorld()->OverlapAnyTestByObjectType(FVector(200,200,115),FQuat::Identity,
                FCollisionObjectQueryParams(ECC_Pawn),FCollisionShape::MakeBox(FVector(60,4,115)),Params)) return;
        }
        Open=!Open;
        Door->SetActorLocation(FVector(Open?80:200,200,115));
    }
    else if(Target && Target->ActorHasTag(TEXT("Switch")) && RoomLight)
        RoomLight->ToggleVisibility();
}

ANightWalker::ANightWalker()
{
    GetCapsuleComponent()->InitCapsuleSize(NightMotion::Radius,NightMotion::Standing);
    auto* Move=GetCharacterMovement();
    Move->GetNavAgentPropertiesRef().bCanCrouch=true;
    Move->SetCrouchedHalfHeight(NightMotion::Low);
    Move->MaxWalkSpeed=NightMotion::Speed(false,false);
    Move->MaxWalkSpeedCrouched=NightMotion::Speed(false,true);
    Move->MaxAcceleration=2350;
    Move->BrakingDecelerationWalking=1900;
    Move->GroundFriction=6;
    Move->MaxStepHeight=30;
    bUseControllerRotationYaw=true;
    Eyes=CreateDefaultSubobject<UCameraComponent>(TEXT("Eyes"));
    Eyes->SetupAttachment(GetCapsuleComponent());
    Eyes->bUsePawnControlRotation=true;
    Eyes->SetRelativeLocation(FVector(0,0,74));
    Eyes->SetFieldOfView(100);
    Lamp=CreateDefaultSubobject<USpotLightComponent>(TEXT("Torch"));
    Lamp->SetupAttachment(Eyes);
    Lamp->SetCastShadows(false);
    Lamp->SetAttenuationRadius(1150);
    Lamp->SetIntensity(4200);
    Lamp->SetOuterConeAngle(28);
    Lamp->SetVisibility(false);
}
void ANightWalker::SetupPlayerInputComponent(UInputComponent* Input)
{
    Super::SetupPlayerInputComponent(Input);
    Input->BindAxis("Forward",this,&ANightWalker::Forward);
    Input->BindAxis("Side",this,&ANightWalker::Side);
    Input->BindAxis("LookX",this,&ANightWalker::LookX);
    Input->BindAxis("LookY",this,&ANightWalker::LookY);
    Input->BindKey(EKeys::LeftShift,IE_Pressed,this,&ANightWalker::Run);
    Input->BindKey(EKeys::LeftShift,IE_Released,this,&ANightWalker::Walk);
    Input->BindKey(EKeys::LeftControl,IE_Pressed,this,&ANightWalker::Duck);
    Input->BindKey(EKeys::LeftControl,IE_Released,this,&ANightWalker::Stand);
    Input->BindKey(EKeys::E,IE_Pressed,this,&ANightWalker::Interact);
    Input->BindKey(EKeys::F,IE_Pressed,this,&ANightWalker::Torch);
    Input->BindKey(EKeys::Tab,IE_Pressed,this,&ANightWalker::Phone);
}
void ANightWalker::Forward(float V){ if(V) AddMovementInput(GetActorForwardVector(),V); }
void ANightWalker::Side(float V){ if(V) AddMovementInput(GetActorRightVector(),V); }
void ANightWalker::LookX(float V){ AddControllerYawInput(V*Sens); }
void ANightWalker::LookY(float V){ AddControllerPitchInput(V*Sens*(Invert?-1:1)); }
void ANightWalker::Run(){ Running=true; GetCharacterMovement()->MaxWalkSpeed=NightMotion::Speed(true,false); }
void ANightWalker::Walk(){ Running=false; GetCharacterMovement()->MaxWalkSpeed=NightMotion::Speed(false,false); }
void ANightWalker::Duck(){ Crouch(); }
void ANightWalker::Stand(){ UnCrouch(); }
void ANightWalker::OnStartCrouch(float Adjust,float Scaled)
{
    Super::OnStartCrouch(Adjust,Scaled);
    View.Eye+=Adjust;
}
void ANightWalker::OnEndCrouch(float Adjust,float Scaled)
{
    Super::OnEndCrouch(Adjust,Scaled);
    View.Eye-=Adjust;
}
void ANightWalker::CalcCamera(float Delta,FMinimalViewInfo& Out)
{
    float Z=View.Update(Delta,GetVelocity().Size2D(),GetCharacterMovement()->IsMovingOnGround(),bIsCrouched,Bob);
    // Keep eyes inside the current capsule even when entering a low passage.
    Z=FMath::Min(Z,GetCapsuleComponent()->GetUnscaledCapsuleHalfHeight()-7.f);
    Eyes->SetRelativeLocation(FVector(0,0,Z));
    Eyes->GetCameraView(Delta,Out);
}
AActor* ANightWalker::Focus() const
{
    FHitResult Hit;
    FVector Start=Eyes->GetComponentLocation();
    GetWorld()->LineTraceSingleByChannel(Hit,Start,Start+Eyes->GetForwardVector()*230,ECC_Visibility,
        FCollisionQueryParams(NAME_None,false,this));
    return Hit.GetActor();
}
void ANightWalker::Interact()
{
    if(auto* Mode=GetWorld()->GetAuthGameMode<ANightMode>()) Mode->Use(Focus());
}
void ANightWalker::Phone()
{
    Raised=!Raised && Battery>0;
    if(!GetWorldTimerManager().IsTimerActive(BatteryTimer) && Raised)
        GetWorldTimerManager().SetTimer(BatteryTimer,this,&ANightWalker::Drain,1.f,true);
}
void ANightWalker::Torch()
{
    if(Battery<=0) return;
    Lamp->ToggleVisibility();
    if(!GetWorldTimerManager().IsTimerActive(BatteryTimer) && Lamp->IsVisible())
        GetWorldTimerManager().SetTimer(BatteryTimer,this,&ANightWalker::Drain,1.f,true);
}
void ANightWalker::Drain()
{
    Battery=FMath::Max(0.f,Battery-DrainRate*((Raised?.06f:0.f)+(Lamp->IsVisible()?.14f:0.f)));
    if(Battery<=0){ Raised=false; Lamp->SetVisibility(false); }
    if(!Raised && !Lamp->IsVisible()) GetWorldTimerManager().ClearTimer(BatteryTimer);
}
