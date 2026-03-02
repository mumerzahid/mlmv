#!/bin/bash
mkdir -p build

flutter drive \
--driver=test_driver/integration_driver.dart \
--target=integration_test/extras_test.dart \
-d chrome \
--dart-define-from-file=prod.env \
--web-port=8080 \
--browser-dimension=1080,1080 | tee build/test_output.txt

TEST_OUTPUT=$(<build/test_output.txt)

#different var if error in $?
RESULT_BADGE="![Integration Test](https://img.shields.io/badge/Integration%20Test-Failed-red.svg)"
if [ $? -eq 0 ]; then
 RESULT_BADGE="![Integration Test](https://img.shields.io/badge/Integration%20Test-Passed-green.svg)"
fi

cat > build/integration_test_comment.md << EOF
# Integration Test Output

$RESULT_BADGE

<details>
  <summary>Log</summary>

  \`\`\`
$TEST_OUTPUT
\`\`\`

</details>
EOF