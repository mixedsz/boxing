local L0_1, L1_1, L2_1
L0_1 = RegisterNUICallback
L1_1 = "UseButton"
function L2_1(A0_2)
  local L1_2, L2_2, L3_2, L4_2, L5_2, L6_2
  L1_2 = A0_2.action
  if "close" == L1_2 then
    InMenu = false
    L1_2 = SetNuiFocus
    L2_2 = false
    L3_2 = false
    L1_2(L2_2, L3_2)
    L1_2 = EnableMinimap
    L1_2()
    L1_2 = Joined
    if L1_2 then
      L1_2 = InBet
      if not L1_2 then
        Joined = false
        CurrentArea = nil
        L1_2 = {}
        CurrentAreaTable = L1_2
        L1_2 = TriggerServerEvent
        L2_2 = "brutal_boxing:server:removejoin"
        L1_2(L2_2)
      end
    end
    L1_2 = InBoxing
    if not L1_2 then
      L1_2 = InParty
      if not L1_2 then
        L1_2 = InBet
        if not L1_2 then
          CurrentArea = nil
          L1_2 = {}
          CurrentAreaTable = L1_2
        end
      end
    end
  else
    L1_2 = A0_2.action
    if "join" == L1_2 then
      L1_2 = TriggerServerEvent
      L2_2 = "brutal_boxing:server:join"
      L3_2 = CurrentArea
      L4_2 = tonumber
      L5_2 = A0_2.place
      L4_2 = L4_2(L5_2)
      L5_2 = tonumber
      L6_2 = A0_2.totalwins
      L5_2, L6_2 = L5_2(L6_2)
      L1_2(L2_2, L3_2, L4_2, L5_2, L6_2)
    else
      L1_2 = A0_2.action
      if "leave" == L1_2 then
        L1_2 = TriggerServerEvent
        L2_2 = "brutal_boxing:server:leave"
        L3_2 = CurrentArea
        L4_2 = tonumber
        L5_2 = A0_2.place
        L4_2, L5_2, L6_2 = L4_2(L5_2)
        L1_2(L2_2, L3_2, L4_2, L5_2, L6_2)
      else
        L1_2 = A0_2.action
        if "start" == L1_2 then
          L1_2 = TriggerServerEvent
          L2_2 = "brutal_boxing:server:start"
          L3_2 = CurrentArea
          L4_2 = A0_2.rounds
          L5_2 = A0_2.gloves
          L6_2 = A0_2.bet
          L1_2(L2_2, L3_2, L4_2, L5_2, L6_2)
        else
          L1_2 = A0_2.action
          if "bet" == L1_2 then
            L1_2 = A0_2.amount
            if nil ~= L1_2 then
              L1_2 = A0_2.amount
              if "" ~= L1_2 then
                L1_2 = TriggerServerEvent
                L2_2 = "brutal_boxing:server:bet"
                L3_2 = CurrentArea
                L4_2 = tonumber
                L5_2 = A0_2.player
                L4_2 = L4_2(L5_2)
                L5_2 = tonumber
                L6_2 = A0_2.amount
                L5_2, L6_2 = L5_2(L6_2)
                L1_2(L2_2, L3_2, L4_2, L5_2, L6_2)
              end
            end
          end
        end
      end
    end
  end
end
L0_1(L1_1, L2_1)
