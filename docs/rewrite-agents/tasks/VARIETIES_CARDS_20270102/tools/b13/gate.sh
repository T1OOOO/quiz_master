set -e
cd /home/user/quiz_master; python3 tool/content/build_variety_guides.py; python3 tool/content/build_variety_guides.py --check
cd next/apps/quiz_app; /opt/fl/flutter/bin/dart format lib/variety_page.dart lib/variety_reader.dart lib/ui_text.dart test/variety_guide_test.dart test/variety_page_test.dart | tail -1
/opt/fl/flutter/bin/flutter analyze --no-pub lib test 2>&1 | grep "error •\|warning •" || echo analyze clean
bash /tmp/quiz-cards/suite.sh </dev/null 2>&1 | grep -E "passed|failed|\[E\]|Expected|Actual" | tail
