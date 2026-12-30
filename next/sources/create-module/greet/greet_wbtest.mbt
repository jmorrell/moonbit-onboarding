///|
test "clean_name trims whitespace" {
  inspect(clean_name("  Ada  "), content="Ada")
  inspect(clean_name("   "), content="")
}
