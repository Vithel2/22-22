#pragma once
#include <cmath>
namespace NightMotion
{
constexpr int Radius=34, Standing=90, Low=56;
constexpr float Speed(bool Running,bool Crouched)
{
    return Crouched ? 145.f : Running ? 545.f : 315.f;
}
struct View
{
    float Eye=74, Phase=0, Weight=0;
    float Update(float Delta,float Velocity,bool Ground,bool Crouched,bool Bob)
    {
        const float Blend=1.f-std::exp(-16.f*Delta);
        Eye+=((Crouched ? 39.f : 74.f)-Eye)*Blend;
        const float Target=(Ground && Bob && Velocity>5) ? std::fmin(1.f,Velocity/545.f) : 0.f;
        Weight+=(Target-Weight)*Blend;
        if(Target>0) Phase=std::fmod(Phase+Velocity*Delta*0.036f,6.2831853f);
        return Eye+0.95f*Weight*std::sin(Phase);
    }
};
}
