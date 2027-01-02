extends GutTest
## Input validation for the Supabase client; no network calls are made by these tests.

func test_display_name_validation() -> void:
	assert_true(CloudAccount.is_valid_display_name("Operator"))
	assert_true(CloudAccount.is_valid_display_name("مقاتل"))
	assert_false(CloudAccount.is_valid_display_name(""))
	assert_false(CloudAccount.is_valid_display_name("A"))
	assert_false(CloudAccount.is_valid_display_name("ThisDisplayNameIsTooLongForTheProfile"))


func test_email_validation() -> void:
	assert_true(CloudAccount.is_valid_email("player@example.com"))
	assert_false(CloudAccount.is_valid_email(""))
	assert_false(CloudAccount.is_valid_email("player example.com"))
	assert_false(CloudAccount.is_valid_email("@example.com"))
	assert_false(CloudAccount.is_valid_email("player@@example.com"))
