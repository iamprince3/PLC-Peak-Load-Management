"""Independent arithmetic/reference model for the published ST scheduler.

This does not launch CODESYS or replace native simulation evidence.
"""
from fractions import Fraction
import unittest

RATINGS = (80,70,60,40,60,50,40,30,80,60,40,20,45,35,25,15,40,30,20,10)
PROTECTED = (0,4,8,12,16)

def run(mode, limit=700):
    queue = [0]*20
    requested = delivered = 0
    demand = []
    for minute in range(1,61):
        for i,power in enumerate(RATINGS):
            if i in PROTECTED or 1 <= minute <= 15 or 31 <= minute <= 45:
                requested += power
                if i not in PROTECTED:
                    queue[i] += 1
        selected = sum(RATINGS[i] for i in PROTECTED)
        infeasible = selected > limit
        candidates = [i for i in range(20) if queue[i] > 0]
        score = lambda i: (20-i) + (10*queue[i] if mode == 'adaptive' else 0)
        for i in sorted(candidates,key=score,reverse=True):
            if mode == 'baseline' or (not infeasible and selected + RATINGS[i] <= limit):
                selected += RATINGS[i]
                queue[i] -= 1
        delivered += selected
        demand.append(selected)
        assert requested == delivered + sum(q*p for q,p in zip(queue,RATINGS))
    return {'peak_kW':max(demand),
            'energy_kWh':Fraction(delivered,60),
            'pending_kWh':Fraction(requested-delivered,60),
            'over_limit_minutes':sum(x>limit for x in demand),
            'peak_15min_block_kW':max(Fraction(sum(demand[i:i+15]),15) for i in range(0,60,15))}

class ReferenceTests(unittest.TestCase):
    def test_baseline_known_arithmetic(self):
        ob=run('baseline')
        self.assertEqual(ob['peak_kW'],850)
        self.assertEqual(ob['energy_kWh'],Fraction(1155,2))
        self.assertEqual(ob['over_limit_minutes'],30)

    def test_managed_deliver_same_energy(self):
        for mode in ('priority','adaptive'):
            ob=run(mode)
            self.assertLessEqual(ob['peak_kW'],700)
            self.assertEqual(ob['energy_kWh'],Fraction(1155,2))
            self.assertEqual(ob['pending_kWh'],0)
            self.assertEqual(ob['over_limit_minutes'],0)

    def test_infeasible_protected_capacity(self):
        for mode in ('priority','adaptive'):
            ob=run(mode,250)
            self.assertEqual(ob['peak_kW'],305)
            self.assertGreater(ob['pending_kWh'],0)
            self.assertEqual(ob['over_limit_minutes'],60)

if __name__=='__main__':
    unittest.main()

