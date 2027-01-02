cd /home/user/quiz_master/next/apps/quiz_app; S=/tmp/quiz-cards
rm -rf build/unit_test_assets; /opt/fl/flutter/bin/flutter test --no-pub test/atlas_search_test.dart > $S/warm.log 2>&1 || { echo WARM FAIL; exit 1; }
find test -name '*_test.dart' | sort > $S/tests.txt; rm -f $S/p.a*; split -n r/3 $S/tests.txt $S/p.
for p in aa ab ac; do /opt/fl/flutter/bin/flutter test --no-pub -j 2 $(cat $S/p.$p) > $S/t3.$p.log 2>&1 & done; wait
for p in aa ab ac; do tail -1 $S/t3.$p.log; grep -aoE "\+[0-9]+( -[0-9]+)?:" $S/t3.$p.log | tail -1; grep -aE "\[E\]" $S/t3.$p.log | sed 's/^[^/]*//'; done
