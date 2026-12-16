#include <initializer_list>
#include "../Source/Night2222/Motion.h"
#include <cassert>
#include <cstdio>
using namespace NightMotion;
int main()
{
    static_assert(2*Radius<120 && Standing*2<230);
    static_assert(2*Low<130 && 2*Standing>130);
    assert(Speed(true,false)>Speed(false,false));
    assert(Speed(true,true)==Speed(false,true));
    for(int Rate : {30,60,90,120,240})
    {
        View V;
        float Dt=1.f/Rate;
        for(int I=0;I<Rate*10;++I)
        {
            float Z=V.Update(Dt,545,true,false,true);
            assert(Z>=73 && Z<=75);
        }
        assert(std::fabs(V.Update(0,545,true,false,true)-(74+.95*std::sin(196.2)))<.003);
        for(int I=0;I<Rate;++I) V.Update(Dt,0,true,true,false);
        assert(std::fabs(V.Eye-39)<.001 && V.Weight<.001);
        for(int I=0;I<Rate;++I) V.Update(Dt,315,true,false,false);
        assert(std::fabs(V.Eye-74)<.001 && V.Weight<.001);
        std::printf("%d Hz simulation OK\n",Rate);
    }
}
